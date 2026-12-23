# frozen_string_literal: true

require 'yaml'

require 'device_detector/version'
require 'device_detector/version_compare'
require 'device_detector/metadata_extractor'
require 'device_detector/version_extractor'
require 'device_detector/model_extractor'
require 'device_detector/name_extractor'
require 'device_detector/memory_cache'
require 'device_detector/parser'
require 'device_detector/bot'
require 'device_detector/client'
require 'device_detector/device'
require 'device_detector/os'
require 'device_detector/browser'
require 'device_detector/client_hint'
require 'device_detector/vendor_fragment'

class DeviceDetector
  # Clients that only run on TVs
  TV_CLIENTS = [
    'Kylo', 'Espial TV Browser', 'LUJO TV Browser', 'LogicUI TV Browser', 'Open TV Browser', 'Seraphic Sraf',
    'Opera Devices', 'Crow Browser', 'Vewd Browser', 'TiviMate', 'Quick Search TV', 'QJY TV Browser', 'TV Bro',
    'Redline', 'Odin'
  ].freeze

  attr_reader :client_hint, :user_agent

  def initialize(user_agent, headers = nil)
    @client_hint = ClientHint.new(headers)
    @client_hints_given = !(headers.nil? || headers.empty?)
    @user_agent = encode_user_agent_if_needed(user_agent)
  end

  def encode_user_agent_if_needed(user_agent)
    return if user_agent.nil?
    return user_agent if user_agent.encoding.name == 'UTF-8'

    user_agent.encode('utf-8', 'binary', undef: :replace)
  end

  def name
    client.name
  end

  def full_version
    client.full_version
  end

  def os_family
    os.family
  end

  def os_name
    os.name
  end

  def os_full_version
    os.full_version
  end

  def device_name
    device_info[:model]
  end

  def device_brand
    device_info[:brand]
  end

  def device_type
    device_info[:type]
  end

  def known?
    client.known?
  end

  def bot?
    bot.bot?
  end

  def bot_name
    bot.name
  end

  class << self
    class Configuration
      attr_accessor :max_cache_keys

      def to_hash
        {
          max_cache_keys: max_cache_keys
        }
      end
    end

    def config
      @config ||= Configuration.new
    end

    def cache
      @cache ||= MemoryCache.new(config.to_hash)
    end

    def configure
      @config = Configuration.new
      yield(config)
    end
  end

  private

  # Matomo skips parsing user agents without any letter, unless client hints were sent
  # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/DeviceDetector.php#L603-L608
  def parsed_user_agent
    @parsed_user_agent ||= if @client_hints_given || user_agent.to_s.match?(/[a-z]/i)
                             user_agent.to_s
                           else
                             ''
                           end
  end

  def bot
    @bot ||= Bot.new(user_agent)
  end

  def client
    @client ||= Client.new(parsed_user_agent, client_hint)
  end

  def device
    @device ||= Device.new(parsed_user_agent, client_hint)
  end

  def os
    @os ||= OS.new(parsed_user_agent, client_hint)
  end

  def vendor_fragment
    @vendor_fragment ||= VendorFragment.new(parsed_user_agent)
  end

  def device_info
    @device_info ||= parse_device
  end

  # Port of Matomo's DeviceDetector::parseDevice()
  # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/DeviceDetector.php#L881-L1144
  # rubocop:disable Metrics/AbcSize, Metrics/CyclomaticComplexity
  # rubocop:disable Metrics/MethodLength, Metrics/PerceivedComplexity
  def parse_device
    type = device.type
    # If no model could be parsed from useragent, we use the one from client hints if available
    model = device.name || presence(client_hint.model)
    # If no brand has been assigned try to match by known vendor fragments
    brand = device.brand || vendor_fragment.name

    os_name = os.name
    os_version = os_full_version.to_s

    # if it's fake UA then it's best not to identify it as Apple running Android OS or GNU/Linux
    if brand == 'Apple' && !OS::APPLE_OS_NAMES.include?(os_name)
      type = nil
      brand = nil
      model = nil
    end

    # Assume all devices running iOS / Mac OS are from Apple
    brand = 'Apple' if brand.nil? && OS::APPLE_OS_NAMES.include?(os_name)

    # Assume all devices running ThinOS are from Dell
    brand = 'Dell' if brand.nil? && os_name == 'ThinOS'

    # All devices containing VR fragment are assumed to be a wearable
    type = 'wearable' if type.nil? && android_vr_fragment?

    # Chrome on Android passes the device type based on the keyword 'Mobile'
    # If it is present the device should be a smartphone, otherwise it's a tablet
    # See https://developer.chrome.com/multidevice/user-agent#chrome_for_android_user_agent
    # Note: We do not check for browser (family) here, as there might be mobile apps using Chrome,
    # that won't have a detected browser, but can still be detected. So we check the useragent for
    # Chrome instead.
    if type.nil? && os_family == 'Android' && match_user_agent('Chrome/[.0-9]*')
      type = match_user_agent('(?:Mobile|eliboM)') ? 'smartphone' : 'tablet'
    end

    # Some UA contain the fragment 'Pad/APad', so we assume those devices as tablets
    type = 'tablet' if type == 'smartphone' && match_user_agent('Pad/APad')

    # Some UA contain the fragment 'Android; Tablet;' or 'Opera Tablet', so we assume those devices
    # as tablets
    type = 'tablet' if type.nil? && (android_tablet_fragment? || match_user_agent('Opera Tablet'))

    # Some user agents simply contain the fragment 'Android; Mobile;', so we assume those devices
    # as smartphones
    type = 'smartphone' if type.nil? && android_mobile_fragment?

    # Android up to 3.0 was designed for smartphones only. But as 3.0, which was tablet only, was
    # published too late, there were a bunch of tablets running with 2.x
    # With 4.0 the two trees were merged and it is for smartphones and tablets
    #
    # So were are expecting that all devices running Android < 2 are smartphones
    # Devices running Android 3.X are tablets. Device type of Android 2.X and 4.X+ are unknown
    if type.nil? && os_name == 'Android' && !os_version.empty?
      if VersionCompare.compare(os_version, '2.0').negative?
        type = 'smartphone'
      elsif VersionCompare.compare(os_version, '3.0') >= 0 && VersionCompare.compare(os_version, '4.0').negative?
        type = 'tablet'
      end
    end

    # All detected feature phones running android are more likely a smartphone
    type = 'smartphone' if type == 'feature phone' && os_family == 'Android'

    # All unknown devices under running Java ME are more likely a features phones
    type = 'feature phone' if os_name == 'Java ME' && type.nil?

    # All devices running KaiOS are more likely features phones
    type = 'feature phone' if os_name == 'KaiOS'

    # According to http://msdn.microsoft.com/en-us/library/ie/hh920767(v=vs.85).aspx
    # Internet Explorer 10 introduces the "Touch" UA string token. If this token is present at the
    # end of the UA string, the computer has touch capability, and is running Windows 8 (or later).
    # This UA string will be transmitted on a touch-enabled system running Windows 8 (RT)
    #
    # As most touch enabled devices are tablets and only a smaller part are desktops/notebooks we
    # assume that all Windows 8 touch devices are tablets.
    if type.nil? &&
       (os_name == 'Windows RT' || (os_name == 'Windows' && VersionCompare.compare(os_version, '8') >= 0)) &&
       touch_enabled?
      type = 'tablet'
    end

    # All devices running Puffin Secure Browser that contain letter 'D' are assumed to be desktops
    type = 'desktop' if type.nil? && match_user_agent('Puffin/(?:\d+[.\d]+)[LMW]D')

    # All devices running Puffin Web Browser that contain letter 'P' are assumed to be smartphones
    type = 'smartphone' if type.nil? && match_user_agent('Puffin/(?:\d+[.\d]+)[AIFLW]P')

    # All devices running Puffin Web Browser that contain letter 'T' are assumed to be tablets
    type = 'tablet' if type.nil? && match_user_agent('Puffin/(?:\d+[.\d]+)[AILW]T')

    # All devices running Opera TV Store are assumed to be a tv
    type = 'tv' if match_user_agent('Opera TV Store| OMI/')

    # All devices running Coolita OS are assumed to be a tv
    if os_name == 'Coolita OS'
      type = 'tv'
      brand = 'coocaa'
    end

    # All devices running VIDAA are assumed to be a tv
    type = 'tv' if os_name == 'VIDAA'

    # All devices that contain Andr0id in string are assumed to be a tv
    if !%w[tv wearable peripheral].include?(type) &&
       match_user_agent('Andr0id|(?:Android(?: UHD)?|Google) TV|\(lite\) TV|BRAVIA|Firebolt| TV$')
      type = 'tv'
    end

    # All devices running Tizen TV or SmartTV are assumed to be a tv
    type = 'tv' if type.nil? && match_user_agent('SmartTV|Tizen.+ TV .+$')

    # Devices running those clients are assumed to be a TV
    type = 'tv' if TV_CLIENTS.include?(name)

    # All devices containing TV fragment are assumed to be a tv
    type = 'tv' if type.nil? && match_user_agent('\(TV;')

    # Set device type desktop if string ua contains desktop
    type = 'desktop' if type != 'desktop' && desktop_fragment?

    # set device type to desktop for all devices running a desktop os that were not detected as
    # another device type
    type = 'desktop' if type.nil? && desktop?

    { type: type, model: model, brand: brand }
  end
  # rubocop:enable Metrics/MethodLength, Metrics/PerceivedComplexity
  # rubocop:enable Metrics/AbcSize, Metrics/CyclomaticComplexity

  def presence(string)
    string unless string.empty?
  end

  def android_tablet_fragment?
    match_user_agent('Android( [.0-9]+)?; Tablet;|Tablet(?! PC)|.*\-tablet$')
  end

  def android_mobile_fragment?
    match_user_agent('Android( [.0-9]+)?; Mobile;|.*\-mobile$')
  end

  def android_vr_fragment?
    match_user_agent('Android( [.0-9]+)?; Mobile VR;| VR ')
  end

  def desktop_fragment?
    match_user_agent('(?:Desktop|PC)(?: (x(?:32|64)|WOW64))?;')
  end

  def touch_enabled?
    match_user_agent('Touch')
  end

  def uses_mobile_browser?
    client.browser? && client.mobile_only_browser?
  end

  def desktop?
    return false if os_name.nil? || os_name == 'UNK'

    # Check for browsers available for mobile devices only
    return false if uses_mobile_browser?

    OS.desktop_os?(os_name)
  end

  def match_user_agent(src)
    DETECTOR_REGEXES.get_or_set(src) do
      Regexp.new("(?:^|[^A-Z_-])(?:#{src})", Regexp::IGNORECASE)
    end.match?(parsed_user_agent)
  end

  DETECTOR_REGEXES = MemoryCache.new({})
  private_constant :DETECTOR_REGEXES
end
