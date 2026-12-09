#!/usr/bin/env ruby

gem_home = Gem.paths.home

puts "fixing bundle installed gems in #{gem_home}"

# default gem => [default version to remove]
default_gem_list = {
  resolv: "0.2.1",
  uri: "0.12.4",
  erb: "2.2.3",
  zlib: "2.1.1",
}

default_gem_list.each do |gem_name, version|
  puts "Checking #{gem_name} gem installation..."
  gem_info = `gem info #{gem_name}`

  if gem_info.include?("default):") && gem_info.match?(/#{gem_name} \([0-9., ]*#{version}[0-9., ]*\)/)
    # Extract the default gem path
    default_path = gem_info.match(/default\): (.+)$/)[1]

    if default_path
      gemspec_path = File.join(default_path.strip, "specifications", "default", "#{gem_name}-#{version}.gemspec")

      if File.exist?(gemspec_path)
        puts "Removing default #{gem_name} gemspec: #{gemspec_path}"
        File.delete(gemspec_path)
      end
    end

    puts "Installing #{gem_name} gem..."
    system("gem install #{gem_name}") or raise "gem install #{gem_name} failed" # NOSONAR
    puts "#{gem_name} gem installed successfully"
  end
end
