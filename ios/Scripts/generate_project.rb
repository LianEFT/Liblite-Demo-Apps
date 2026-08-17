#!/usr/bin/env ruby

require "xcodeproj"
require "fileutils"

root = File.expand_path("..", __dir__)
project_path = File.join(root, "MasterPassKitDemo.xcodeproj")
project = Xcodeproj::Project.new(project_path)

app_target = project.new_target(:application, "MasterPassKitDemo", :ios, "13.4")
test_target = project.new_target(:unit_test_bundle, "MasterPassKitDemoTests", :ios, "13.4")

app_group = project.main_group.new_group("App", "App")
app_files = %w[
  AppDelegate.swift
  SceneDelegate.swift
  InputValidator.swift
  DiagnosticLogger.swift
  DiagnosticViewController.swift
].map { |name| app_group.new_file(name) }
app_target.add_file_references(app_files)

tests_group = project.main_group.new_group("AppTests", "AppTests")
test_files = [tests_group.new_file("InputValidatorTests.swift")]
test_target.add_file_references(test_files)
test_target.add_dependency(app_target)

frameworks_group = project.main_group.new_group("Frameworks", "Frameworks")
framework_ref = frameworks_group.new_file("MasterPassKit.xcframework")
app_target.frameworks_build_phase.add_file_reference(framework_ref, true)

embed_phase = app_target.new_copy_files_build_phase("Embed Frameworks")
embed_phase.dst_subfolder_spec = "10"
embed_file = embed_phase.add_file_reference(framework_ref, true)
embed_file.settings = { "ATTRIBUTES" => ["CodeSignOnCopy", "RemoveHeadersOnCopy"] }

app_target.build_configurations.each do |config|
  config.build_settings["PRODUCT_BUNDLE_IDENTIFIER"] = "com.ukheshe.liblitedemo"
  config.build_settings["PRODUCT_NAME"] = "$(TARGET_NAME)"
  config.build_settings["INFOPLIST_FILE"] = "App/Info.plist"
  config.build_settings["GENERATE_INFOPLIST_FILE"] = "NO"
  config.build_settings["SWIFT_VERSION"] = "5.0"
  config.build_settings["IPHONEOS_DEPLOYMENT_TARGET"] = "13.4"
  config.build_settings["TARGETED_DEVICE_FAMILY"] = "1,2"
  config.build_settings["CODE_SIGN_STYLE"] = "Automatic"
  config.build_settings["FRAMEWORK_SEARCH_PATHS"] = "$(inherited) $(PROJECT_DIR)/Frameworks"
  config.build_settings["LD_RUNPATH_SEARCH_PATHS"] = "$(inherited) @executable_path/Frameworks"
  config.build_settings["OTHER_LDFLAGS"] = "$(inherited) -ObjC"
  config.build_settings["ENABLE_USER_SCRIPT_SANDBOXING"] = "YES"
end

test_target.build_configurations.each do |config|
  config.build_settings["PRODUCT_BUNDLE_IDENTIFIER"] = "com.ukheshe.liblitedemo.tests"
  config.build_settings["GENERATE_INFOPLIST_FILE"] = "YES"
  config.build_settings["SWIFT_VERSION"] = "5.0"
  config.build_settings["IPHONEOS_DEPLOYMENT_TARGET"] = "13.4"
  config.build_settings["CODE_SIGN_STYLE"] = "Automatic"
  config.build_settings["TEST_HOST"] = "$(BUILT_PRODUCTS_DIR)/MasterPassKitDemo.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/MasterPassKitDemo"
  config.build_settings["BUNDLE_LOADER"] = "$(TEST_HOST)"
end

project.recreate_user_schemes
project.save
Xcodeproj::XCScheme.share_scheme(project_path, "MasterPassKitDemo")
Xcodeproj::XCScheme.share_scheme(project_path, "MasterPassKitDemoTests")
FileUtils.rm_rf(File.join(project_path, "xcuserdata"))

puts "Generated #{project_path}"
