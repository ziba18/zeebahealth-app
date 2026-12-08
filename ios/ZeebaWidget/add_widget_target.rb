#!/usr/bin/env ruby
# Adds the home-screen widget (ios/ZeebaWidget) to Runner.xcodeproj. Run ONCE, from the ios/ folder, and only
# after the Apple account has what the widget needs (ios/ZeebaWidget/README.md): until then the app's release
# build would stop signing, which is why this is a script and not already in the project.
#
#   cd ios && ruby ZeebaWidget/add_widget_target.rb [path/to/Runner.xcodeproj]
#
# Needs the xcodeproj gem (it comes with CocoaPods; `gem install xcodeproj` otherwise).
require 'xcodeproj'

NAME = 'ZeebaWidget'
BUNDLE_ID = 'com.zeebahealth.app.ZeebaWidget'
APP_GROUP = 'group.com.zeebahealth.app'

path = ARGV[0] || 'Runner.xcodeproj'
project = Xcodeproj::Project.open(path)
abort "#{NAME} is already in #{path}: nothing to do." if project.targets.any? { |t| t.name == NAME }
runner = project.targets.find { |t| t.name == 'Runner' } or abort 'No Runner target found.'
team = runner.build_configurations.map { |c| c.build_settings['DEVELOPMENT_TEAM'] }.compact.first

target = project.new_target(:app_extension, NAME, :ios, '15.0')
group = project.main_group.new_group(NAME, NAME)
target.add_file_references([group.new_file('ZeebaWidget.swift')])
group.new_file('Info.plist')
group.new_file('ZeebaWidget.entitlements')
%w[WidgetKit SwiftUI].each { |f| target.add_system_framework(f) }

target.build_configurations.each do |config|
  s = config.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = BUNDLE_ID
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['INFOPLIST_FILE'] = "#{NAME}/Info.plist"
  s['CODE_SIGN_ENTITLEMENTS'] = "#{NAME}/ZeebaWidget.entitlements"
  s['DEVELOPMENT_TEAM'] = team if team
  s['SWIFT_VERSION'] = '5.0'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
  s['TARGETED_DEVICE_FAMILY'] = '1,2'
  s['SKIP_INSTALL'] = 'YES'
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
  s['APPLICATION_EXTENSION_API_ONLY'] = 'YES'
  # The same version as the app, or App Store Connect rejects the upload. Flutter writes these two into
  # Flutter/Generated.xcconfig, which the Runner target reads; the widget is given them the same way below.
  s['MARKETING_VERSION'] = '$(FLUTTER_BUILD_NAME)'
  s['CURRENT_PROJECT_VERSION'] = '$(FLUTTER_BUILD_NUMBER)'
  s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks']
  # Release is signed by hand in this project (ExportOptions.plist): name the widget's own App Store profile
  # in Xcode (Signing & Capabilities) or in PROVISIONING_PROFILE_SPECIFIER, and add it to ExportOptions.plist.
  s['CODE_SIGN_STYLE'] = config.name == 'Release' ? 'Manual' : 'Automatic'
  # Flutter's build settings (the two version numbers above).
  runner_config = runner.build_configurations.find { |c| c.name == config.name }
  config.base_configuration_reference = runner_config.base_configuration_reference if runner_config
end

# The app carries the widget inside it.
runner.add_dependency(target)
embed = runner.new_copy_files_build_phase('Embed Foundation Extensions')
embed.symbol_dst_subfolder_spec = :plug_ins
embed.add_file_reference(target.product_reference).settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
# Before Flutter's "Thin Binary" script, or Xcode reports a build cycle.
thin = runner.build_phases.find { |p| p.respond_to?(:name) && p.name == 'Thin Binary' }
if thin
  runner.build_phases.delete(embed)
  runner.build_phases.insert(runner.build_phases.index(thin), embed)
end

# The app shares the App Group with the widget.
entitlements = File.join(File.dirname(File.expand_path(path)), 'Runner', 'Runner.entitlements')
if File.exist?(entitlements)
  plist = Xcodeproj::Plist.read_from_path(entitlements)
  groups = (plist['com.apple.security.application-groups'] ||= [])
  groups << APP_GROUP unless groups.include?(APP_GROUP)
  Xcodeproj::Plist.write_to_path(plist, entitlements)
end

project.save
puts "Added #{NAME} (#{BUNDLE_ID}) to #{path}, and #{APP_GROUP} to Runner.entitlements."
puts 'Next: give the Release configuration the widget\'s App Store profile, add it to ExportOptions.plist, build.'
