# frozen_string_literal: true

class DeviceDetector
  # User agent client hints, as sent in Sec-CH-UA-* headers or collected with
  # navigator.userAgentData.getHighEntropyValues() in JavaScript.
  # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/ClientHints.php
  class ClientHint
    FULL_VERSION_LIST_ITEM = /\A"([^"]+)"; ?v="([^"]+)"(?:, )?/

    attr_reader :architecture, :bitness, :model, :platform, :platform_version,
                :ua_full_version, :full_version_list, :app, :form_factors

    def initialize(headers)
      @architecture = ''
      @bitness = ''
      @mobile = false
      @model = ''
      @platform = ''
      @platform_version = ''
      @ua_full_version = ''
      @full_version_list = []
      @app = ''
      @form_factors = []

      headers&.each { |name, value| read_header(name.to_s.downcase.tr('_', '-'), value) }
    end

    def mobile?
      @mobile
    end

    # Brand => version, e.g. { 'Google Chrome' => '120.0.6099.71' }
    def brand_list
      full_version_list.to_h { |item| [item['brand'], item['version']] }
    end

    private

    # rubocop:disable Metrics/CyclomaticComplexity, Metrics/MethodLength
    def read_header(name, value)
      return if empty?(value)
      # any kind of html tag is unexpected as part of those headers
      return if value.is_a?(String) && value.match?(%r{</?[a-z!?][^>]*>?}i)

      case name
      when 'http-sec-ch-ua-arch', 'sec-ch-ua-arch', 'arch', 'architecture'
        @architecture = unquote(value) if value.is_a?(String)
      when 'http-sec-ch-ua-bitness', 'sec-ch-ua-bitness', 'bitness'
        @bitness = unquote(value) if value.is_a?(String)
      when 'http-sec-ch-ua-mobile', 'sec-ch-ua-mobile', 'mobile'
        @mobile = [true, '1', '?1'].include?(value)
      when 'http-sec-ch-ua-model', 'sec-ch-ua-model', 'model'
        @model = unquote(value) if value.is_a?(String)
      when 'http-sec-ch-ua-full-version', 'sec-ch-ua-full-version', 'uafullversion'
        @ua_full_version = unquote(value) if value.is_a?(String)
      when 'http-sec-ch-ua-platform', 'sec-ch-ua-platform', 'platform'
        @platform = unquote(value) if value.is_a?(String)
      when 'http-sec-ch-ua-platform-version', 'sec-ch-ua-platform-version', 'platformversion'
        @platform_version = unquote(value) if value.is_a?(String)
      when 'brands'
        # use this only if no other header already set the list
        @full_version_list = value if full_version_list.empty? && value.is_a?(Array)
      when 'fullversionlist'
        @full_version_list = value if value.is_a?(Array)
      when 'http-sec-ch-ua', 'sec-ch-ua'
        # use this only if no other header already set the list
        read_full_version_list(value) if full_version_list.empty?
      when 'http-sec-ch-ua-full-version-list', 'sec-ch-ua-full-version-list'
        read_full_version_list(value)
      when 'http-x-requested-with', 'x-requested-with'
        @app = value if value.is_a?(String) && value.downcase != 'xmlhttprequest'
      when 'formfactors', 'http-sec-ch-ua-form-factors', 'sec-ch-ua-form-factors'
        read_form_factors(value)
      end
    end
    # rubocop:enable Metrics/CyclomaticComplexity, Metrics/MethodLength

    def read_full_version_list(value)
      return unless value.is_a?(String)

      list = []
      while (match = FULL_VERSION_LIST_ITEM.match(value))
        list << { 'brand' => match[1], 'version' => match[2] }
        value = match.post_match
      end
      @full_version_list = list unless list.empty?
    end

    def read_form_factors(value)
      if value.is_a?(Array)
        @form_factors = value.map(&:downcase) if value.all?(String)
      elsif value.is_a?(String)
        factors = value.downcase.scan(/"([a-z]+)"/).flatten
        @form_factors = factors unless factors.empty?
      end
    end

    def unquote(value)
      value.gsub(/\A"+|"+\z/, '')
    end

    # PHP's empty()
    def empty?(value)
      value.nil? || value == false || value == '' || value == '0' || value == 0 || value == []
    end
  end
end
