Pod::Spec.new do |s|
  s.name             = "tbp_package"
  s.version          = "1.0.0"
  s.summary          = "A Flutter package for thermal Bluetooth label printing"
  s.description      = <<-DESC
A Flutter package for thermal Bluetooth label printing supporting multiple protocols (CPCL, ESC, TSPL, ZPL) on both iOS and Android platforms.
                       DESC
  s.homepage         = "https://github.com/yourusername/tbp_package"
  s.license          = { :file => "../LICENSE" }
  s.author           = { "Your Company" => "email@example.com" }
  s.source           = { :path => "." }
  s.source_files     = "Classes/**/*"
  s.dependency "Flutter"
  s.platform = :ios, "12.0"
  s.pod_target_xcconfig = { "DEFINES_MODULE" => "YES", "EXCLUDED_ARCHS[sdk=iphonesimulator*]" => "i386" }
  s.swift_version = "5.0"
end
