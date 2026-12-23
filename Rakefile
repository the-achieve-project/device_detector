# frozen_string_literal: true

require 'rake'
require 'rake/testtask'

$LOAD_PATH.unshift 'lib'
require 'device_detector'

Rake::TestTask.new do |t|
  t.pattern = 'spec/**/*_spec.rb'
  t.libs.push 'spec'
end

task default: :test

desc 'generate detectable names output for README'
task :detectable_names do
  require 'date'

  bot_names = DeviceDetector::Bot.new('').send(:regexes)
                                 .map { |r| r[:name] }.uniq.sort_by(&:downcase)
  bot_names.delete('$1')
  client_names = DeviceDetector::Client.new('').send(:regexes)
                                       .map { |r| r[:name] }.uniq.sort_by(&:downcase)
  client_names.delete('$1')
  device = DeviceDetector::Device.new('')
  device_paths = device.send(:filepaths)
  device_regexes = device.send(:load_regexes, device_paths)
  device_names = device_regexes.flat_map { |dn| dn[1].keys }.uniq.sort_by(&:downcase)

  today = Date.today.strftime

  puts '## Detectable clients, bots and devices'
  puts
  puts "Updated on #{today}"
  puts
  puts '### Bots'
  puts
  puts bot_names.join(', ')
  puts
  puts '### Clients'
  puts
  puts client_names.join(', ')
  puts
  puts '### Devices'
  puts
  puts device_names.join(', ')
  puts
end

PIWIK_REPO_URL = 'https://github.com/matomo-org/device-detector'
PIWIK_CHECKOUT_LOCATION = ENV.fetch('MATOMO_CHECKOUT', '/tmp/matomo_device_detector')

def get_latest_piwik_checkout
  if File.exist?(PIWIK_CHECKOUT_LOCATION)
    system "cd #{PIWIK_CHECKOUT_LOCATION}; git reset --hard HEAD; git pull origin master"
  else
    system "git clone --depth 1 #{PIWIK_REPO_URL} #{PIWIK_CHECKOUT_LOCATION}"
  end
end

desc 'update regex database from piwik project'
task :update_regexes do
  top = File.expand_path(__dir__)
  get_latest_piwik_checkout
  system "cp -R #{PIWIK_CHECKOUT_LOCATION}/regexes/* #{top}/regexes"
end

desc 'update fixtures from piwik project'
task :update_fixtures do
  top = File.expand_path(__dir__)
  get_latest_piwik_checkout

  fixture_mappings = [
    { target_path: "#{top}/spec/fixtures/detector", source_path: 'Tests/fixtures/*.yml' },
    { target_path: "#{top}/spec/fixtures/client",
      source_path: 'Tests/Parser/Client/fixtures/*.yml' },
    { target_path: "#{top}/spec/fixtures/parser", source_path: 'Tests/Parser/fixtures/*.yml' },
    { target_path: "#{top}/spec/fixtures/device",
      source_path: 'Tests/Parser/Device/fixtures/*.yml' }
  ]

  fixture_mappings.each do |mapping|
    source_path = mapping.fetch(:source_path)
    target_path = mapping.fetch(:target_path)
    system "cp -R #{PIWIK_CHECKOUT_LOCATION}/#{source_path} #{target_path}"
  end
end

# Matomo keeps these tables in PHP, not YAML, so update_regexes does not carry
# them. Each task rewrites the matching constants in lib/device_detector.
module MatomoTables
  module_function

  # The body of a PHP array, without // comments
  def php_array(php, name)
    body = php[/\$#{name} = \[(.*?)\n    \];/m, 1] or raise "#{name} not found"
    body.gsub(%r{^\s*//.*$}, '')
  end

  def php_strings(body)
    body.scan(/'((?:[^'\\]|\\.)*)'/).flatten.map { |s| s.gsub("\\'", "'") }
  end

  def php_pairs(body)
    php_strings(body).each_slice(2).to_a
  end

  def quote(string)
    "'#{string.gsub("'", "\\\\'")}'"
  end

  def hash_constant(const, pairs)
    lines = pairs.map { |k, v| "      #{quote(k)} => #{quote(v)}" }
    "    #{const} = {\n#{lines.join(",\n")}\n    }.freeze"
  end

  # { 'name' => ['client hint', ...] }
  def name_list_constant(const, body)
    lines = body.scan(/'([^']+)'\s*=>\s*\[(.*?)\]/m).map do |name, hints|
      "      #{quote(name)} => [#{php_strings(hints).map { |h| quote(h) }.join(', ')}]"
    end
    "    #{const} = {\n#{lines.join(",\n")}\n    }.freeze"
  end

  def word_rows(words, indent)
    words.each_slice(10).map { |row| "#{indent}#{row.join(' ')}" }.join("\n")
  end

  # Replaces each constant together with the Matomo source link above it.
  def rewrite(path, php_file, replacements)
    commit = `git -C #{PIWIK_CHECKOUT_LOCATION} rev-parse HEAD`.strip
    source = "https://github.com/matomo-org/device-detector/blob/#{commit}/#{php_file}"
    ruby = File.read(path)
    replacements.each do |const, code|
      pattern = /    # https:\/\/github\.com\/matomo-org[^\n]*\n(?:    #[^\n]*\n|\n)*    #{const} = (?:\{.*?\n    \}\.freeze|Set\.new\(.*?\n    \))/m
      ruby.sub!(pattern) { "    # #{source}\n#{code}" } or raise "#{const} not found in #{path}"
    end
    File.write(path, ruby)
  end
end

desc 'update OS name, family, desktop and version-mapping tables from piwik project'
task :update_os_tables do
  top = File.expand_path(__dir__)
  get_latest_piwik_checkout
  t = MatomoTables
  php = File.read("#{PIWIK_CHECKOUT_LOCATION}/Parser/OperatingSystem.php")

  families = t.php_array(php, 'osFamilies').scan(/'([^']+)'\s*=>\s*\[(.*?)\]/m).map do |family, codes|
    "      #{t.quote(family)} => %w[\n#{t.word_rows(t.php_strings(codes), '        ')}\n      ]"
  end
  desktop = t.php_strings(t.php_array(php, 'desktopOsArray')).map { |s| t.quote(s) }

  t.rewrite(
    "#{top}/lib/device_detector/os.rb", 'Parser/OperatingSystem.php',
    'OPERATING_SYSTEMS' => t.hash_constant('OPERATING_SYSTEMS', t.php_pairs(t.php_array(php, 'operatingSystems'))),
    'OS_FAMILIES' => "    OS_FAMILIES = {\n#{families.join(",\n")}\n    }.freeze",
    'FIRE_OS_VERSION_MAPPING' => t.hash_constant('FIRE_OS_VERSION_MAPPING', t.php_pairs(t.php_array(php, 'fireOsVersionMapping'))),
    'LINEAGE_OS_VERSION_MAPPING' => t.hash_constant('LINEAGE_OS_VERSION_MAPPING', t.php_pairs(t.php_array(php, 'lineageOsVersionMapping'))),
    'CLIENT_HINT_MAPPING' => t.name_list_constant('CLIENT_HINT_MAPPING', t.php_array(php, 'clientHintMapping')),
    'DESKTOP_OSS' => "    DESKTOP_OSS = Set.new(\n      [\n        #{desktop.join(', ')}\n      ]\n    )"
  )
end

desc 'update device brand table from piwik project'
task :update_device_tables do
  top = File.expand_path(__dir__)
  get_latest_piwik_checkout
  t = MatomoTables
  php = File.read("#{PIWIK_CHECKOUT_LOCATION}/Parser/Device/AbstractDeviceParser.php")

  t.rewrite(
    "#{top}/lib/device_detector/device.rb", 'Parser/Device/AbstractDeviceParser.php',
    'DEVICE_BRANDS' => t.hash_constant('DEVICE_BRANDS', t.php_pairs(t.php_array(php, 'deviceBrands')))
  )
end

desc 'update browser name, mobile-only and client hint tables from piwik project'
task :update_browser_tables do
  top = File.expand_path(__dir__)
  get_latest_piwik_checkout
  t = MatomoTables
  php = File.read("#{PIWIK_CHECKOUT_LOCATION}/Parser/Client/Browser.php")

  mobile_only = t.php_strings(t.php_array(php, 'mobileOnlyBrowsers'))

  t.rewrite(
    "#{top}/lib/device_detector/browser.rb", 'Parser/Client/Browser.php',
    'AVAILABLE_BROWSERS' => t.hash_constant('AVAILABLE_BROWSERS', t.php_pairs(t.php_array(php, 'availableBrowsers'))),
    'MOBILE_ONLY_BROWSERS' => "    MOBILE_ONLY_BROWSERS = Set.new(\n      %w[\n#{t.word_rows(mobile_only, '        ')}\n      ]\n    )",
    'CLIENT_HINT_MAPPING' => t.name_list_constant('CLIENT_HINT_MAPPING', t.php_array(php, 'clientHintMapping'))
  )
end

desc 'update all tables Matomo keeps in PHP'
task update_tables: %i[update_os_tables update_device_tables update_browser_tables]
