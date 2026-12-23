# frozen_string_literal: true

require 'set'

class DeviceDetector
  # Port of Matomo's Parser/OperatingSystem.php
  # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/OperatingSystem.php
  class OS < Parser
    ANDROID_APPS = %w[
      com.hisense.odinbrowser com.seraphic.openinet.pre
      com.appssppa.idesktoppcbrowser every.browser.inc
    ].freeze

    WINDOWS_MINOR_VERSIONS = { 1 => '7', 2 => '8', 3 => '8.1' }.freeze

    class << self
      # The OS family for an OS name or short name
      def family(label)
        FAMILY_TO_OS[OPERATING_SYSTEMS.key(label) || label]
      end

      def desktop_os?(name)
        DESKTOP_OSS.include?(family(name))
      end

      def mapped_os_version(version, mapping)
        mapping[version] || mapping[version.to_i.to_s]
      end
    end

    def name
      os_info[:name]
    end

    def short_name
      os_info[:short_name]
    end

    def family
      os_info[:family]
    end

    def desktop?
      DESKTOP_OSS.include?(family)
    end

    def full_version
      os_info[:version]
    end

    private

    def os_info
      @os_info ||= parse
    end

    # rubocop:disable Metrics/AbcSize, Metrics/CyclomaticComplexity
    # rubocop:disable Metrics/MethodLength, Metrics/PerceivedComplexity
    def parse
      agent = restore_user_agent_from_client_hints(user_agent.to_s)
      from_hints = os_from_client_hints
      from_agent = os_from_user_agent(agent)

      if from_hints[:name]
        name = from_hints[:name]
        version = from_hints[:version]

        # use version from user agent if none was provided in client hints, but os family from
        # useragent matches
        if version.empty? && self.class.family(name) == self.class.family(from_agent[:name])
          version = from_agent[:version]
        end

        # On Windows, version 0.0.0 can be either 7, 8 or 8.1
        if name == 'Windows' && version == '0.0.0'
          version = from_agent[:version] == '10' ? '' : from_agent[:version]
        end

        version = from_agent[:version] if name == 'Puffin OS'

        # If the OS name detected from client hints matches the OS family from user agent but the
        # os name is another, we use the one from user agent, as it might be more detailed
        if from_agent[:name] != name && self.class.family(from_agent[:name]) == name
          name = from_agent[:name]

          version = '' if %w[LeafOS HarmonyOS].include?(name)
          version = from_agent[:version] if name == 'PICO OS'
          if name == 'Fire OS' && !from_hints[:version].empty?
            version = self.class.mapped_os_version(version, FIRE_OS_VERSION_MAPPING) || ''
          end
        end

        short = from_hints[:short_name]

        # Chrome OS is in some cases reported as Linux in client hints, we fix this only if the
        # version matches
        if name == 'GNU/Linux' && from_agent[:name] == 'Chrome OS' &&
           from_hints[:version] == from_agent[:version]
          name = from_agent[:name]
          short = from_agent[:short_name]
        end

        # Chrome OS is in some cases reported as Android in client hints
        if name == 'Android' && from_agent[:name] == 'Chrome OS'
          name = from_agent[:name]
          version = ''
          short = from_agent[:short_name]
        end

        # Meta Horizon is reported as Linux in client hints
        if name == 'GNU/Linux' && from_agent[:name] == 'Meta Horizon'
          name = from_agent[:name]
          short = from_agent[:short_name]
        end
      elsif from_agent[:name]
        name = from_agent[:name]
        version = from_agent[:version]
        short = from_agent[:short_name]
      else
        return {}
      end

      family = FAMILY_TO_OS[short]
      app = client_hint.app

      if name != 'Android' && ANDROID_APPS.include?(app)
        name = 'Android'
        family = 'Android'
        short = 'ADR'
        version = ''
      end

      if name != 'Lineage OS' && app == 'org.lineageos.jelly'
        name = 'Lineage OS'
        family = 'Android'
        short = 'LEN'
        version = self.class.mapped_os_version(version, LINEAGE_OS_VERSION_MAPPING) || ''
      end

      if name != 'Fire OS' && app == 'org.mozilla.tv.firefox'
        name = 'Fire OS'
        family = 'Android'
        short = 'FIR'
        version = self.class.mapped_os_version(version, FIRE_OS_VERSION_MAPPING) || ''
      end

      short = OPERATING_SYSTEMS.key(name) || short

      { name: name, short_name: short, version: version.empty? ? nil : version, family: family }
    end
    # rubocop:enable Metrics/MethodLength, Metrics/PerceivedComplexity
    # rubocop:enable Metrics/AbcSize, Metrics/CyclomaticComplexity

    # The OS that can be safely detected from client hints
    def os_from_client_hints
      return { version: '' } if client_hint.platform.empty?

      hint_name = apply_client_hint_mapping(client_hint.platform, CLIENT_HINT_MAPPING)
      short, name = OPERATING_SYSTEMS.find { |_, os_name| fuzzy_compare(hint_name, os_name) }
      version = client_hint.platform_version

      if name == 'Windows'
        major_version = version.to_i
        minor_version = version.split('.', 2)[1].to_i

        if major_version.zero?
          version = WINDOWS_MINOR_VERSIONS.fetch(minor_version, version)
        elsif major_version < 11
          version = '10'
        else
          version = '11'
        end
      end

      # On Windows, version 0.0.0 can be either 7, 8 or 8.1, so we return 0.0.0
      version = '' if name != 'Windows' && version != '0.0.0' && version.to_i.zero?

      { name: name, short_name: short, version: build_version(version, []) }
    end

    # The OS that can be detected from the user agent
    def os_from_user_agent(agent)
      regex, match = first_match(regexes, self.class.name, agent)
      return { version: '' } unless regex

      name, short = short_os_data(build_by_match(regex[:name], match))
      return { version: '' } if name.empty?

      version = regex.key?(:version) ? build_version(regex[:version], match) : ''

      regex[:versions]&.each do |version_regex|
        version_match = version_regex[:regex].match(agent)
        next unless version_match

        if version_regex.key?(:name)
          name, short = short_os_data(build_by_match(version_regex[:name], version_match))
        end
        if version_regex.key?(:version)
          version = build_version(version_regex[:version], version_match)
        end
        break
      end

      { name: name, short_name: short, version: version }
    end

    def short_os_data(name)
      short = DOWNCASED_OPERATING_SYSTEMS[name.downcase]
      short ? [OPERATING_SYSTEMS[short], short] : [name, 'UNK']
    end

    # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/OperatingSystem.php
    CLIENT_HINT_MAPPING = {
      'GNU/Linux' => ['Linux'],
      'Mac' => ['MacOS', 'Mac OS X', 'MacIntel'],
      'Puffin OS' => ['Cloud Phone 2.4'],
      'Windows' => ['Win32']
    }.freeze

    # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/OperatingSystem.php
    DESKTOP_OSS = Set.new(
      [
        'AmigaOS', 'IBM', 'GNU/Linux', 'Mac', 'Unix', 'Windows', 'BeOS', 'Chrome OS', 'OpenVMS'
      ]
    )

    # OS short codes mapped to long names
    # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/OperatingSystem.php
    OPERATING_SYSTEMS = {
      'AIX' => 'AIX',
      'AND' => 'Android',
      'AGO' => 'Android Go',
      'ADR' => 'Android TV',
      'ALP' => 'Alpine Linux',
      'AMZ' => 'Amazon Linux',
      'AMG' => 'AmigaOS',
      'ARM' => 'Armadillo OS',
      'ARO' => 'AROS',
      'ATV' => 'tvOS',
      'ARC' => 'ArcaOS',
      'ARL' => 'Arch Linux',
      'AOS' => 'AOSC OS',
      'ASP' => 'ASPLinux',
      'AZU' => 'Azure Linux',
      'BTR' => 'BackTrack',
      'SBA' => 'Bada',
      'BYI' => 'Baidu Yi',
      'BEO' => 'BeOS',
      'BLB' => 'BlackBerry OS',
      'QNX' => 'BlackBerry Tablet OS',
      'PAN' => 'blackPanther OS',
      'BOS' => 'Bliss OS',
      'BMP' => 'Brew',
      'BSN' => 'BrightSignOS',
      'BS1' => 'BSD',
      'CAI' => 'Caixa Mágica',
      'CES' => 'CentOS',
      'CST' => 'CentOS Stream',
      'CLO' => 'Clear Linux OS',
      'CLR' => 'ClearOS Mobile',
      'COS' => 'Chrome OS',
      'CRS' => 'Chromium OS',
      'CHN' => 'China OS',
      'CON' => 'Contiki',
      'COL' => 'Coolita OS',
      'CYN' => 'CyanogenMod',
      'DEB' => 'Debian',
      'DEE' => 'Deepin',
      'DFB' => 'DragonFly',
      'DVK' => 'DVKBuntu',
      'ELE' => 'ElectroBSD',
      'ELM' => 'elementary OS',
      'EUL' => 'EulerOS',
      'FED' => 'Fedora',
      'FEN' => 'Fenix',
      'FOS' => 'Firefox OS',
      'FIR' => 'Fire OS',
      'FOR' => 'Foresight Linux',
      'FRT' => 'FortiOS',
      'FRE' => 'Freebox',
      'BSD' => 'FreeBSD',
      'FRI' => 'FRITZ!OS',
      'FYD' => 'FydeOS',
      'FUC' => 'Fuchsia',
      'GNT' => 'Gentoo',
      'GNX' => 'GENIX',
      'GEO' => 'GEOS',
      'GHO' => 'GhostBSD',
      'GNS' => 'gNewSense',
      'GRI' => 'GridOS',
      'GTV' => 'Google TV',
      'HPX' => 'HP-UX',
      'HAI' => 'Haiku OS',
      'IPA' => 'iPadOS',
      'HAR' => 'HarmonyOS',
      'HNX' => 'HarmonyOS NEXT',
      'HAS' => 'HasCodingOS',
      'HEL' => 'HELIX OS',
      'HYP' => 'HyperOS',
      'IRI' => 'IRIX',
      'INF' => 'Inferno',
      'JME' => 'Java ME',
      'JOL' => 'Joli OS',
      'KOS' => 'KaiOS',
      'KAL' => 'Kali',
      'KAN' => 'Kanotix',
      'KIN' => 'KIN OS',
      'KOB' => 'KoboOS',
      'KOL' => 'KolibriOS',
      'KNO' => 'Knoppix',
      'KTV' => 'KreaTV',
      'KBT' => 'Kubuntu',
      'LIN' => 'GNU/Linux',
      'LEA' => 'LeafOS',
      'LND' => 'LindowsOS',
      'LNS' => 'Linspire',
      'LEN' => 'Lineage OS',
      'LPU' => 'Linpus',
      'LIR' => 'Liri OS',
      'LOO' => 'Loongnix',
      'LBT' => 'Lubuntu',
      'LOS' => 'Lumin OS',
      'LUN' => 'LuneOS',
      'VLN' => 'VectorLinux',
      'MAC' => 'Mac',
      'MAE' => 'Maemo',
      'MAG' => 'Mageia',
      'MDR' => 'Mandriva',
      'SMG' => 'MeeGo',
      'MET' => 'Meta Horizon',
      'MNX' => 'MINIX',
      'MOS' => 'Mocor OS',
      'MCD' => 'MocorDroid',
      'MON' => 'moonOS',
      'EZX' => 'Motorola EZX',
      'MIN' => 'Mint',
      'MLD' => 'MildWild',
      'MOR' => 'MorphOS',
      'MYO' => 'MyOS',
      'NBS' => 'NetBSD',
      'MTK' => 'MTK / Nucleus',
      'MRE' => 'MRE',
      'NXT' => 'NeXTSTEP',
      'NWS' => 'NEWS-OS',
      'WII' => 'Nintendo',
      'NDS' => 'Nintendo Mobile',
      'NOV' => 'Nova',
      'NTX' => 'NuttX',
      'OS2' => 'OS/2',
      'T64' => 'OSF1',
      'OSS' => 'openSUSE',
      'OBS' => 'OpenBSD',
      'OHS' => 'OpenHarmony',
      'OVS' => 'OpenVMS',
      'OVZ' => 'OpenVZ',
      'OWR' => 'OpenWrt',
      'OTV' => 'Opera TV',
      'ORA' => 'Oracle Linux',
      'ORD' => 'Ordissimo',
      'ORS' => 'Orsay',
      'PAR' => 'Pardus',
      'PCL' => 'PCLinuxOS',
      'PIC' => 'PICO OS',
      'PLN' => 'Plan 9',
      'PLA' => 'Plasma Mobile',
      'PSP' => 'PlayStation Portable',
      'PS3' => 'PlayStation',
      'PVE' => 'Proxmox VE',
      'PUF' => 'Puffin OS',
      'PUR' => 'PureOS',
      'QTP' => 'Qtopia',
      'PIO' => 'Raspberry Pi OS',
      'RAS' => 'Raspbian',
      'RHT' => 'Red Hat',
      'RST' => 'Red Star',
      'RED' => 'RedOS',
      'REV' => 'Revenge OS',
      'RIS' => 'risingOS',
      'ROS' => 'RISC OS',
      'ROC' => 'Rocky Linux',
      'ROK' => 'Roku OS',
      'RSO' => 'Rosa',
      'ROU' => 'RouterOS',
      'REM' => 'Remix OS',
      'RRS' => 'Resurrection Remix OS',
      'REX' => 'REX',
      'RZD' => 'RazoDroiD',
      'RXT' => 'RTOS & Next',
      'SAB' => 'Sabayon',
      'SSE' => 'SUSE',
      'SAF' => 'Sailfish OS',
      'SCI' => 'Scientific Linux',
      'SEE' => 'SeewoOS',
      'SER' => 'SerenityOS',
      'SIR' => 'Sirin OS',
      'SLW' => 'Slackware',
      'SMA' => 'Smartisan OS',
      'SOS' => 'Solaris',
      'SBL' => 'Star-Blade OS',
      'STM' => 'SteamOS',
      'SYL' => 'Syllable',
      'SYM' => 'Symbian',
      'SYS' => 'Symbian OS',
      'S40' => 'Symbian OS Series 40',
      'S60' => 'Symbian OS Series 60',
      'SY3' => 'Symbian^3',
      'TEN' => 'TencentOS',
      'THN' => 'ThinOS',
      'TDX' => 'ThreadX',
      'TIT' => 'Titan OS',
      'TIZ' => 'Tizen',
      'TIV' => 'TiVo OS',
      'TOS' => 'TmaxOS',
      'TUR' => 'Turbolinux',
      'UBT' => 'Ubuntu',
      'ULT' => 'ULTRIX',
      'UOS' => 'UOS',
      'VEG' => 'Vega OS',
      'VID' => 'VIDAA',
      'VIZ' => 'ViziOS',
      'WAS' => 'watchOS',
      'WER' => 'Wear OS',
      'WTV' => 'WebTV',
      'WHS' => 'Whale OS',
      'WIN' => 'Windows',
      'WCE' => 'Windows CE',
      'WIO' => 'Windows IoT',
      'WMO' => 'Windows Mobile',
      'WPH' => 'Windows Phone',
      'WRT' => 'Windows RT',
      'WPO' => 'WoPhone',
      'XBX' => 'Xbox',
      'XBT' => 'Xubuntu',
      'YAS' => 'YaOS',
      'YOD' => 'YodaOS-Master',
      'YNS' => 'YunOS',
      'ZEN' => 'Zenwalk',
      'ZOR' => 'ZorinOS',
      'IOS' => 'iOS',
      'POS' => 'palmOS',
      'WEB' => 'Webian',
      'WOS' => 'webOS'
    }.freeze

    DOWNCASED_OPERATING_SYSTEMS = OPERATING_SYSTEMS.each_with_object({}) do |(short, long), h|
      h[long.downcase] ||= short
    end.freeze

    APPLE_OS_NAMES = Set.new(%w[iPadOS tvOS watchOS iOS Mac]).freeze

    # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/OperatingSystem.php
    OS_FAMILIES = {
      'Android' => %w[
        AND CYN FIR REM RZD MLD MCD YNS GRI HAR
        ADR CLR BOS REV LEN SIR RRS WER PIC ARM
        HEL BYI RIS PUF LEA MET SMA AGO HYP MYO
        YOD YAS
      ],
      'AmigaOS' => %w[
        AMG MOR ARO
      ],
      'BlackBerry' => %w[
        BLB QNX
      ],
      'Brew' => %w[
        BMP
      ],
      'BeOS' => %w[
        BEO HAI
      ],
      'Chrome OS' => %w[
        COS CRS FYD SEE
      ],
      'Firefox OS' => %w[
        FOS KOS
      ],
      'Gaming Console' => %w[
        WII PS3
      ],
      'Google TV' => %w[
        GTV
      ],
      'IBM' => %w[
        OS2 ARC
      ],
      'iOS' => %w[
        IOS ATV WAS IPA
      ],
      'RISC OS' => %w[
        ROS
      ],
      'GNU/Linux' => %w[
        LIN ARL DEB KNO MIN UBT KBT XBT LBT FED
        RHT VLN MDR GNT SAB SLW SSE CES BTR SAF
        ORD TOS RSO DEE FRE MAG FEN CAI PCL HAS
        LOS DVK ROK OWR OTV KTV PUR PLA FUC PAR
        FOR MON KAN ZEN LND LNS CHN AMZ TEN CST
        NOV ROU ZOR RED KAL ORA VID TIV BSN RAS
        UOS PIO FRI LIR WEB SER ASP AOS LOO EUL
        SCI ALP CLO ROC OVZ PVE RST EZX GNS JOL
        TUR QTP WPO PAN VIZ AZU COL OSS ELM LPU
        KOB FRT
      ],
      'Mac' => %w[
        MAC
      ],
      'Mobile Gaming Console' => %w[
        PSP NDS XBX STM
      ],
      'OpenHarmony' => %w[
        OHS HNX
      ],
      'OpenVMS' => %w[
        OVS
      ],
      'Real-time OS' => %w[
        MTK TDX MRE JME REX RXT KOL MOS NTX
      ],
      'Other Mobile' => %w[
        WOS POS SBA TIZ SMG MAE LUN GEO CON
      ],
      'Symbian' => %w[
        SYM SYS SY3 S60 S40
      ],
      'Unix' => %w[
        SOS AIX HPX BSD NBS OBS DFB SYL IRI T64
        INF ELE GNX ULT NWS NXT SBL BS1 GHO PLN
        MNX THN
      ],
      'WebTV' => %w[
        WTV
      ],
      'Windows' => %w[
        WIN
      ],
      'Windows Mobile' => %w[
        WPH WMO WCE WRT WIO KIN
      ],
      'Other Smart TV' => %w[
        WHS TIT ORS VEG
      ]
    }.freeze

    FAMILY_TO_OS = OS_FAMILIES.each_with_object({}) do |(family, oss), h|
      oss.each { |os| h[os] = family }
    end.freeze

    # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/OperatingSystem.php
    FIRE_OS_VERSION_MAPPING = {
      '16' => '16',
      '15' => '16',
      '14' => '14',
      '13' => '14',
      '12' => '14',
      '11' => '8',
      '10' => '8',
      '9' => '7',
      '7' => '6',
      '5' => '5',
      '4.4.3' => '4.5.1',
      '4.4.2' => '4',
      '4.2.2' => '3',
      '4.0.3' => '3',
      '4.0.2' => '3',
      '4' => '2',
      '2' => '1'
    }.freeze

    # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/OperatingSystem.php
    LINEAGE_OS_VERSION_MAPPING = {
      '17' => '24',
      '16' => '23',
      '15' => '22',
      '14' => '21',
      '13' => '20.0',
      '12.1' => '19.1',
      '12' => '19.0',
      '11' => '18.0',
      '10' => '17.0',
      '9' => '16.0',
      '8.1.0' => '15.1',
      '8.0.0' => '15.0',
      '7.1.2' => '14.1',
      '7.1.1' => '14.1',
      '7.0' => '14.0',
      '6.0.1' => '13.0',
      '6.0' => '13.0',
      '5.1.1' => '12.1',
      '5.0.2' => '12.0',
      '5.0' => '12.0',
      '4.4.4' => '11.0',
      '4.3' => '10.2',
      '4.2.2' => '10.1',
      '4.0.4' => '9.1.0'
    }.freeze

    def filenames
      ['oss.yml']
    end
  end
end
