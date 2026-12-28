#!/usr/bin/env ruby
require "xcodeproj"

def ensure_file(group, path)
  group.files.find { |file| file.path == path } || group.new_file(path)
end

def add_source(target, file_ref)
  refs = target.source_build_phase.files_references
  target.source_build_phase.add_file_reference(file_ref) unless refs.include?(file_ref)
end

def add_resource(target, file_ref)
  refs = target.resources_build_phase.files_references
  target.resources_build_phase.add_file_reference(file_ref) unless refs.include?(file_ref)
end

def configure_project(project_path, platform:, deployment:, app_bundle_id:, widget_bundle_id:, runner_entitlements:)
  project = Xcodeproj::Project.open(project_path)
  runner = project.targets.find { |target| target.name == "Runner" }
  raise "Runner target missing in #{project_path}" unless runner

  project_dir = File.dirname(project_path)
  widget_dir = File.join(project_dir, "QuestionWidget")
  group = project.main_group.find_subpath("QuestionWidget", true)
  group.set_source_tree("<group>")
  group.path = "QuestionWidget"

  catalog = ensure_file(group, "QuestionCatalog.swift")
  store = ensure_file(group, "QuestionWidgetStore.swift")
  widget = ensure_file(group, "QuestionWidget.swift")
  bundle = ensure_file(group, "QuestionWidgetBundle.swift")
  en_strings = ensure_file(group, "en.lproj/Localizable.strings")
  uk_strings = ensure_file(group, "uk.lproj/Localizable.strings")

  runner.source_build_phase.add_file_reference(catalog) unless runner.source_build_phase.files_references.include?(catalog)
  runner.source_build_phase.add_file_reference(store) unless runner.source_build_phase.files_references.include?(store)
  runner.build_configurations.each do |config|
    config.build_settings["CODE_SIGN_ENTITLEMENTS"] =
      if platform == :osx && config.name == "Release"
        "Runner/Release.entitlements"
      else
        runner_entitlements
      end
    config.build_settings["CODE_SIGN_STYLE"] = "Automatic"
    config.build_settings["PRODUCT_BUNDLE_IDENTIFIER"] = app_bundle_id
  end

  target_name = "LifeCoachQuestionWidgetExtension"
  extension = project.targets.find { |target| target.name == target_name }
  unless extension
    extension = project.new_target(:app_extension, target_name, platform, deployment)
  end
  extension.product_name = target_name
  [catalog, store, widget, bundle].each { |file| add_source(extension, file) }
  [en_strings, uk_strings].each { |file| add_resource(extension, file) }

  extension.build_configurations.each do |config|
    settings = config.build_settings
    settings["PRODUCT_BUNDLE_IDENTIFIER"] = widget_bundle_id
    settings["PRODUCT_NAME"] = "$(TARGET_NAME)"
    settings["CODE_SIGN_STYLE"] = "Automatic"
    settings["CODE_SIGN_ENTITLEMENTS"] = "QuestionWidget/QuestionWidget.entitlements"
    settings["INFOPLIST_FILE"] = "QuestionWidget/Info.plist"
    settings["GENERATE_INFOPLIST_FILE"] = "NO"
    settings["SKIP_INSTALL"] = "YES"
    settings["APPLICATION_EXTENSION_API_ONLY"] = "YES"
    settings["SWIFT_VERSION"] = "5.0"
    settings["CURRENT_PROJECT_VERSION"] = "17"
    settings["MARKETING_VERSION"] = "1.1.7"
    if platform == :ios
      settings["IPHONEOS_DEPLOYMENT_TARGET"] = deployment
      settings["TARGETED_DEVICE_FAMILY"] = "1,2"
    else
      settings["MACOSX_DEPLOYMENT_TARGET"] = deployment
    end
    team = runner.build_configurations.first.build_settings["DEVELOPMENT_TEAM"]
    settings["DEVELOPMENT_TEAM"] = team if team
  end

  unless runner.dependencies.any? { |dependency| dependency.target == extension }
    runner.add_dependency(extension)
  end
  embed_phase = runner.copy_files_build_phases.find { |phase| phase.name == "Embed App Extensions" }
  embed_phase ||= runner.new_copy_files_build_phase("Embed App Extensions")
  embed_phase.dst_subfolder_spec = "13"
  unless embed_phase.files_references.include?(extension.product_reference)
    build_file = embed_phase.add_file_reference(extension.product_reference)
    build_file.settings = { "ATTRIBUTES" => ["CodeSignOnCopy", "RemoveHeadersOnCopy"] }
  end

  target_attributes = project.root_object.attributes["TargetAttributes"] ||= {}
  target_attributes[extension.uuid] ||= {}
  target_attributes[extension.uuid]["CreatedOnToolsVersion"] ||= "16.0"
  target_attributes[extension.uuid]["ProvisioningStyle"] = "Automatic"
  project.save
  puts "Configured #{platform} widget extension #{widget_bundle_id}"
end

root = File.expand_path("..", __dir__)
configure_project(
  File.join(root, "ios/Runner.xcodeproj"),
  platform: :ios,
  deployment: "15.0",
  app_bundle_id: "com.turskyi.lifecoach",
  widget_bundle_id: "com.turskyi.lifecoach.LifeCoachQuestionWidgetExtension",
  runner_entitlements: "Runner/Runner.entitlements"
)
configure_project(
  File.join(root, "macos/Runner.xcodeproj"),
  platform: :osx,
  deployment: "12.0",
  app_bundle_id: "com.turskyi.lifecoach",
  widget_bundle_id: "com.turskyi.lifecoach.LifeCoachQuestionWidgetExtension",
  runner_entitlements: "Runner/DebugProfile.entitlements"
)
