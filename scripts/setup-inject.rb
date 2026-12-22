# Helper for setup-inject.sh. Requires the xcodeproj gem already in this repo's Gemfile.
require 'logger'
require 'xcodeproj'
require 'fileutils'
require 'tmpdir'
require 'shellwords'

root, injection_app = ARGV
abort 'Usage: setup-inject.rb REPOSITORY_ROOT INJECTION_APP' unless root && injection_app

project_path = File.join(root, 'ios/rn_on_cloud_ios_simulator.xcodeproj')
view_path = File.join(root, 'ios/rn_on_cloud_ios_simulator/ContentView.swift')
app_path = File.join(root, 'ios/rn_on_cloud_ios_simulator/IOSApp.swift')
project = Xcodeproj::Project.open(project_path)
target = project.targets.find { |candidate| candidate.name == 'rn_on_cloud_ios_simulator' }
abort 'Expected native app target not found; no files changed.' unless target

view = File.read(view_path)
app = File.read(app_path)
original_view = view.dup
original_app = app.dup

# Deliberately target this project's single ContentView, not every Swift file.
# Fail instead of guessing when the source has an unfamiliar shape.
declaration = /^struct ContentView\s*:\s*View\s*\{\s*$/
abort 'Expected one ContentView declaration; no files changed.' unless view.scan(declaration).length == 1
unless view.match?(/^import Inject\s*$/)
  abort 'Expected import SwiftUI; no files changed.' unless view.match?(/^import SwiftUI\s*$/)
  view = view.sub(/^import SwiftUI\s*$/, "import SwiftUI\nimport Inject")
end
unless view.include?('@ObserveInjection')
  view = view.sub(declaration) { |line| "#{line.rstrip}\n    @ObserveInjection var inject" }
end
unless view.match?(/^\s*\.enableInjection\(\)\s*$/)
  # Closing brace must have exactly the body's declaration indentation.
  # Swift parsing below verifies the transformed file before anything is saved.
  body_pattern = /^(?<indent>[ \t]*)var body:\s*some View\s*\{[ \t]*\n(?<content>.*?)(?<close>^\k<indent>\})/m
  abort 'Expected exactly one body property; no files changed.' unless view.scan(/var body:\s*some View/).length == 1
  match = view.match(body_pattern)
  abort 'Cannot safely locate ContentView.body; no files changed.' unless match
  indent = match[:indent]
  # Group makes the injection modifier apply to the entire body expression.
  content = match[:content].lines.map { |line| "    #{line}" }.join
  replacement = "#{indent}var body: some View {\n#{indent}    Group {\n" \
                "#{content}#{indent}    }\n#{indent}    .enableInjection()\n#{match[:close]}"
  view = view.sub(body_pattern) { replacement }
end

app_declaration = /^struct IOSApp\s*:\s*App\s*\{\s*$/
abort 'Expected one IOSApp declaration; no files changed.' unless app.scan(app_declaration).length == 1
loader_start = '  // BEGIN setup-inject loader'
loader_end = '  // END setup-inject loader'
bundle_path = File.join(injection_app, 'Contents/Resources/iOSInjection.bundle')
# Quote paths safely for Swift string literals (including $ in checkout names).
swift_string = lambda do |value|
  '"' + value.gsub('\\') { '\\\\' }.gsub('"') { '\\"' }
             .gsub("\n", '\n').gsub("\r", '\r').gsub("\t", '\t') + '"'
end
loader = <<~SWIFT.lines.map { |line| "  #{line}" }.join.rstrip
  // BEGIN setup-inject loader
  #if DEBUG && targetEnvironment(simulator)
  init() {
      setenv("INJECTION_DIRECTORIES", #{swift_string.call(root)}, 1)
      if Bundle(path: #{swift_string.call(bundle_path)})?.load() != true {
          print("InjectionIII bundle failed to load; check its installation path.")
      }
  }
  #endif
  // END setup-inject loader
SWIFT
if app.include?(loader_start)
  abort 'Incomplete injection loader markers; no files changed.' unless app.include?(loader_end)
  app = app.sub(/#{Regexp.escape(loader_start)}.*?#{Regexp.escape(loader_end)}/m) { loader }
else
  # Never add a second initializer over an existing user-defined one.
  abort 'IOSApp already has an initializer; integrate the loader manually.' if app.match?(/\binit\s*\(/)
  app = app.sub(app_declaration) { |line| "#{line.rstrip}\n#{loader}\n" }
end

# Parse only: module/package resolution is performed by xcodebuild later.
Dir.mktmpdir('inject-swift-parse-') do |directory|
  { 'ContentView.swift' => view, 'IOSApp.swift' => app }.each do |name, source|
    path = File.join(directory, name)
    File.write(path, source)
    abort "Swift syntax check failed for #{name}; no files changed." unless system(
      'xcrun', 'swiftc', '-frontend', '-parse', path
    )
  end
end

url = 'https://github.com/krzysztofzablocki/Inject.git'
package = project.root_object.package_references.find do |reference|
  reference.respond_to?(:repositoryURL) && reference.repositoryURL.to_s.sub(/\.git$/, '') == url.sub(/\.git$/, '')
end
unless package
  package = project.new(Xcodeproj::Project::Object::XCRemoteSwiftPackageReference)
  package.repositoryURL = url
  package.requirement = { 'kind' => 'upToNextMajorVersion', 'minimumVersion' => '1.2.4' }
  project.root_object.package_references << package
end
product = target.package_product_dependencies.find { |dependency| dependency.product_name == 'Inject' }
unless product
  product = project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
  product.product_name = 'Inject'
  product.package = package
  target.package_product_dependencies << product
end
unless target.frameworks_build_phase.files.any? { |file| file.product_ref == product }
  build_file = project.new(Xcodeproj::Project::Object::PBXBuildFile)
  build_file.product_ref = product
  target.frameworks_build_phase.files << build_file
end

debug = target.build_configurations.find { |configuration| configuration.name == 'Debug' }
abort 'Debug configuration missing; no files changed.' unless debug
settings = debug.build_settings
key = 'OTHER_LDFLAGS[sdk=iphonesimulator*]'
flags = settings[key] || settings['OTHER_LDFLAGS'] || ['$(inherited)']
flags = flags.is_a?(Array) ? flags.dup : Shellwords.split(flags)
unless flags.each_cons(2).any? { |pair| pair == ['-Xlinker', '-interposable'] }
  flags += ['-Xlinker', '-interposable']
end
settings[key] = flags
settings['EMIT_FRONTEND_COMMAND_LINES'] = 'YES'
conditions = settings['SWIFT_ACTIVE_COMPILATION_CONDITIONS'] || ['$(inherited)']
conditions = conditions.is_a?(Array) ? conditions.dup : Shellwords.split(conditions)
conditions << 'DEBUG' unless conditions.include?('DEBUG')
settings['SWIFT_ACTIVE_COMPILATION_CONDITIONS'] = conditions

# Validate everything before writing, and keep a unique backup of each changed file.
Dir.mktmpdir('inject-project-') do |directory|
  staged_project = File.join(directory, File.basename(project_path))
  project.save(staged_project)
  project_file = File.join(project_path, 'project.pbxproj')
  changes = {
    project_file => File.binread(File.join(staged_project, 'project.pbxproj')),
    view_path => view,
    app_path => app
  }.reject { |path, contents| File.binread(path) == contents }
  if changes.empty?
    puts 'Inject project/source configuration already up to date.'
  else
    backup = File.join(root, '.inject-backups', "#{Time.now.utc.strftime('%Y%m%dT%H%M%S')}-#{Process.pid}")
    changes.each_key do |path|
      destination = File.join(backup, path.delete_prefix(root + File::SEPARATOR))
      FileUtils.mkdir_p(File.dirname(destination))
      FileUtils.cp(path, destination)
    end
    changes.each do |path, contents|
      File.binwrite(path, contents)
      puts "Updated #{path.delete_prefix(root + File::SEPARATOR)}"
    end
    puts "Original files backed up in #{backup}"
  end
end
