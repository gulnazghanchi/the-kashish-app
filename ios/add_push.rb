require 'xcodeproj'

project_path = 'Runner.xcodeproj'
project = Xcodeproj::Project.open(project_path)

# Find the Runner target
target = project.targets.find { |t| t.name == 'Runner' }

# Create entitlements file
entitlements_path = 'Runner/Runner.entitlements'
unless File.exist?(entitlements_path)
  File.open(entitlements_path, 'w') do |file|
    file.write(<<-XML)
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>aps-environment</key>
	<string>development</string>
</dict>
</plist>
    XML
  end
end

# Add entitlements file to the project group if not exists
runner_group = project.main_group.find_subpath(File.join('Runner'), true)
entitlements_file_ref = runner_group.files.find { |f| f.path == 'Runner.entitlements' }
unless entitlements_file_ref
  entitlements_file_ref = runner_group.new_reference('Runner.entitlements')
end

# Update build settings to use the entitlements file
target.build_configurations.each do |config|
  config.build_settings['CODE_SIGN_ENTITLEMENTS'] = 'Runner/Runner.entitlements'
end

# Enable Push Notifications capability in the pbxproj metadata
attributes = project.root_object.attributes['TargetAttributes'] || {}
attributes[target.uuid] ||= {}
attributes[target.uuid]['SystemCapabilities'] ||= {}
attributes[target.uuid]['SystemCapabilities']['com.apple.Push'] = { 'enabled' => '1' }
project.root_object.attributes['TargetAttributes'] = attributes

project.save
puts "Push Notifications capability added and entitlements file updated."
