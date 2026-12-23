# frozen_string_literal: true

class DeviceDetector
  # Detects the client (browser, mobile app, feed reader, ...) the way Matomo's
  # DeviceDetector::parseClient() does: the first client parser with a result wins.
  # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/DeviceDetector.php#L861-L876
  class Client < Parser
    PARSERS = [
      ['feed reader', 'client/feed_readers.yml'],
      ['mobile app', 'client/mobile_apps.yml'],
      ['mediaplayer', 'client/mediaplayers.yml'],
      ['pim', 'client/pim.yml'],
      ['browser', nil],
      ['library', 'client/libraries.yml']
    ].freeze

    # X-Requested-With app ids of mobile apps
    APP_HINTS = YAML.load_file(File.join(ROOT, 'regexes', 'client', 'hints', 'apps.yml')).freeze

    def name
      info[:name]
    end

    def full_version
      version = info[:version]
      version unless version.nil? || version.empty?
    end

    def known?
      !info.empty?
    end

    def browser?
      info[:type] == 'browser'
    end

    def mobile_only_browser?
      DeviceDetector::Browser.mobile_only_browser?(name)
    end

    private

    def info
      @info ||= detect_client || {}
    end

    def detect_client
      PARSERS.each do |type, filename|
        result = parse_client(type, filename)
        return result.merge(type: type) if result
      end
      nil
    end

    def parse_client(type, filename)
      case type
      when 'browser' then Browser.new(user_agent, client_hint).parse
      when 'mobile app' then parse_mobile_app(filename)
      else parse_regex_file(filename)
      end
    end

    # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/Client/AbstractClientParser.php#L47-L69
    def parse_regex_file(filename)
      regex, match = first_match(regexes_for(filepaths_for(filename)), filename)
      return unless regex

      { name: build_by_match(regex[:name], match), version: build_version(regex[:version], match) }
    end

    # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/Client/MobileApp.php#L104-L125
    def parse_mobile_app(filename)
      result = parse_regex_file(filename) || { name: '', version: '' }
      app_name = APP_HINTS[client_hint.app]
      result = { name: app_name, version: '' } if app_name && app_name != result[:name]

      result unless result[:name].empty?
    end

    def filepaths_for(filename)
      [[filename.to_sym, File.join(ROOT, 'regexes', filename)]]
    end
  end
end
