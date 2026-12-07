#!/usr/bin/env ruby

gem_home = Gem.paths.home

puts "fixing bundle installed gems in #{gem_home}"

# default gem => [default version to remove, version to install]
default_gem_list = {
  "resolv" => ["0.2.1", "0.2.3"],
  "erb" => ["2.2.3", ">= 4.0.4.1"],
}

default_gem_list.each do |name, (old_version, new_version)|
  puts "Checking #{name} gem installation..."
  info = `gem info #{name}`

  next unless info.include?("Installed at (default):") && info.match?(/#{name} \([0-9., ]*#{Regexp.escape(old_version)}[0-9., ]*\)/)

  default_path = info.match(/Installed at \(default\): (.+)$/)[1]
  gemspec_path = File.join(default_path.strip, "specifications", "default", "#{name}-#{old_version}.gemspec")

  if File.exist?(gemspec_path)
    puts "Removing default #{name} gemspec: #{gemspec_path}"
    File.delete(gemspec_path)
  end

  puts "Installing #{name} gem..."
  system("gem", "install", name, "-v", new_version) or raise "gem install #{name} failed"
  puts "#{name} gem installed successfully"
end
