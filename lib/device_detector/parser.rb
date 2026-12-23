# frozen_string_literal: true

class DeviceDetector
  # Base parser, modelled on Matomo's Parser/AbstractParser.php
  # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/AbstractParser.php
  class Parser
    ROOT = File.expand_path('../..', __dir__)

    REGEX_CACHE = ::DeviceDetector::MemoryCache.new({})
    private_constant :REGEX_CACHE

    DESKTOP_FRAGMENT_EXCLUSIONS = [
      'CE-HTML',
      ' Mozilla/|Andr[o0]id|Tablet|Mobile|iPhone|Windows Phone|ricoh|OculusBrowser',
      'PicoBrowser|Lenovo|compatible; MSIE|Trident/|Tesla/|XBOX|FBMD/|ARM; ?([^)]+)',
      'Steam'
    ].join('|')
    private_constant :DESKTOP_FRAGMENT_EXCLUSIONS

    CLIENT_HINTS_FRAGMENT =
      %r{Android (?:1[0-7][.\d]*; (?:K(?: Build/|[;)])|[A-Za-z0-9]{10}; U;.+)|1[0-7]\)) AppleWebKit}i
    private_constant :CLIENT_HINTS_FRAGMENT

    def initialize(user_agent, client_hint = ClientHint.new(nil))
      @user_agent = user_agent
      @client_hint = client_hint
    end

    attr_reader :user_agent, :client_hint

    def name
      from_cache(['name', self.class.name, user_agent]) do
        NameExtractor.new(user_agent, regex_meta).call
      end
    end

    def full_version
      from_cache(['full_version', self.class.name, user_agent]) do
        VersionExtractor.new(user_agent, regex_meta).call
      end
    end

    private

    def regex_meta
      @regex_meta ||= matching_regex || {}
    end

    def matching_regex
      from_cache([self.class.name, user_agent]) do
        regexes.find { |r| user_agent =~ r[:regex] }
      end
    end

    # The first regex of the list matching the user agent, with its match data.
    def first_match(regex_list, cache_key, agent = user_agent)
      from_cache(['first_match', cache_key, agent]) do
        match = nil
        meta = regex_list.find { |r| match = r[:regex].match(agent) }
        meta && [meta, match]
      end
    end

    def match_user_agent(src, agent = user_agent)
      REGEX_CACHE.get_or_set([self.class.name, src]) { build_regex(src) }.match(agent)
    end

    # Replaces $1, $2, ... with the matching groups
    def build_by_match(item, match)
      item.to_s.gsub(/\$(\d)/) { match[Regexp.last_match(1).to_i].to_s }.strip
    end

    def build_version(version, match)
      build_by_match(version, match).tr('_', '.').gsub(/\A[ .]+|[ .]+\z/, '')
    end

    # Compares two strings ignoring case and spaces
    def fuzzy_compare(value1, value2)
      value1.downcase.delete(' ') == value2.downcase.delete(' ')
    end

    # Maps a name reported in client hints to the name used here, using a
    # { name => [client hint names] } table
    def apply_client_hint_mapping(name, mapping)
      mapping.each do |mapped_name, hints|
        return mapped_name if hints.any? { |hint| hint.downcase == name.downcase }
      end
      name
    end

    # Chrome reduces the user agent to e.g. 'Android 10; K' and sends the real
    # device model in client hints, so put it back in before parsing.
    def restore_user_agent_from_client_hints(agent)
      model = client_hint.model
      return agent if model.empty?

      if user_agent_client_hints_fragment?(agent)
        os_version = client_hint.platform_version.empty? ? '10' : client_hint.platform_version
        agent = agent.gsub(/Android (?:10[.\d]*; K|1[1-7])/) { "Android #{os_version}; #{model}" }
      end

      return agent unless desktop_fragment?(agent)

      agent
        .gsub('X11; Linux x86_64') { "X11; Linux x86_64; #{model}" }
        .gsub('Windows NT 10.0; Win64; x64') { "Windows NT 10.0; Win64; x64; #{model}" }
    end

    # The user agent contains 'Windows NT' or 'X11; Linux x86_64'
    def desktop_fragment?(agent = user_agent)
      match_user_agent('(?:Windows (?:NT|IoT)|X11; Linux x86_64)', agent) &&
        !match_user_agent(DESKTOP_FRAGMENT_EXCLUSIONS, agent)
    end

    # The user agent contains a reduced 'Android 10; K' fragment
    def user_agent_client_hints_fragment?(agent = user_agent)
      CLIENT_HINTS_FRAGMENT.match?(agent) && !agent.downcase.include?('telegram-android/')
    end

    def regexes
      @regexes ||= regexes_for(filepaths)
    end

    def filenames
      raise NotImplementedError
    end

    def filepaths
      filenames.map do |filename|
        [filename.to_sym, File.join(ROOT, 'regexes', filename)]
      end
    end

    def regexes_for(file_paths)
      REGEX_CACHE.get_or_set(file_paths) do
        load_regexes(file_paths).flat_map { |path, regex| parse_regexes(path, regex) }
      end
    end

    def load_regexes(file_paths)
      file_paths.map do |path, full_path|
        object = YAML.load_file(full_path)
        object = rewrite_device_object!(object) if device_yml_file?(full_path)
        object = rewrite_vendor_object!(object) if vendor_yml_file?(full_path)

        [path, symbolize_keys!(object)]
      end
    end

    def device_yml_file?(file_path)
      file_path.include?('/regexes/device/')
    end

    def vendor_yml_file?(file_path)
      file_path.include?('/regexes/vendorfragments')
    end

    def rewrite_vendor_object!(object)
      object.map { |key, values| values.map { |v| { 'regex_name' => key, 'regex' => v } } }.flatten
    end

    def rewrite_device_object!(object)
      # YAML reads numeric brand keys (e.g. 8848) as Integers; symbolize_keys!
      # only walks String keys, so stringify them here.
      object.map { |key, value| [key.to_s, { 'regex_name' => key.to_s }.merge!(value)] }.to_h
    end

    def symbolize_keys!(object)
      case object
      when Array
        object.map! { |v| symbolize_keys!(v) }
      when Hash
        keys = object.keys
        keys.each do |k|
          object[k.to_sym] = symbolize_keys!(object.delete(k)) if k.is_a?(String)
        end
      end
      object
    end

    def parse_regexes(path, raw_regexes)
      raw_regexes.map do |meta|
        raise "invalid device spec: #{meta.inspect}" unless meta[:regex].is_a? String

        meta[:regex] = build_regex(meta[:regex])
        meta[:versions].each { |v| v[:regex] = build_regex(v[:regex]) } if meta.key?(:versions)
        meta[:path] = path
        meta
      end
    end

    def build_regex(src)
      Regexp.new("(?:^|[^A-Z0-9_-]|[^A-Z0-9-]_|sprd-|MZ-)(?:#{src})", Regexp::IGNORECASE)
    end

    def from_cache(key, &block)
      DeviceDetector.cache.get_or_set(key, &block)
    end
  end
end
