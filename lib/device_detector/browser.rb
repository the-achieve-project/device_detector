# frozen_string_literal: true

class DeviceDetector
  # Port of Matomo's Parser/Client/Browser.php (without engine detection)
  # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/Client/Browser.php
  class Browser < Parser
    # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/Client/Browser.php
    AVAILABLE_BROWSERS = {
      'V1' => 'Via',
      '1P' => 'Pure Mini Browser',
      '4P' => 'Pure Lite Browser',
      '1R' => 'Raise Fast Browser',
      'R1' => 'Rabbit Private Browser',
      'FQ' => 'Fast Browser UC Lite',
      'FJ' => 'Fast Explorer',
      '1L' => 'Lightning Browser',
      '1C' => 'Cake Browser',
      '1I' => 'IE Browser Fast',
      '1V' => 'Vegas Browser',
      '1O' => 'OH Browser',
      '3O' => 'OH Private Browser',
      '1X' => 'XBrowser Mini',
      '1S' => 'Sharkee Browser',
      '2L' => 'Lark Browser',
      '3P' => 'Pluma',
      '1A' => 'Anka Browser',
      'AZ' => 'Azka Browser',
      '1D' => 'Dragon Browser',
      '1E' => 'Easy Browser',
      'DW' => 'Dark Web Browser',
      'D6' => 'Dark Browser',
      '18' => '18+ Privacy Browser',
      '1B' => '115 Browser',
      'DM' => '1DM Browser',
      '1M' => '1DM+ Browser',
      '2B' => '2345 Browser',
      '3B' => '360 Secure Browser',
      '37' => '360 Speed Browser',
      '36' => '360 Phone Browser',
      '7B' => '7654 Browser',
      'AA' => 'Avant Browser',
      'AB' => 'ABrowse',
      '00' => 'Ace',
      '4A' => 'Acoo Browser',
      'BW' => 'AdBlock Browser',
      'A7' => 'Adult Browser',
      '8A' => 'Ai Browser',
      'A9' => 'Airfind Secure Browser',
      'AF' => 'ANT Fresco',
      'AG' => 'ANTGalio',
      'AL' => 'Aloha Browser',
      'AH' => 'Aloha Browser Lite',
      'A8' => 'ALVA',
      '9A' => 'AltiBrowser',
      'AM' => 'Amaya',
      'A3' => 'Amaze Browser',
      'A5' => 'Amerigo',
      'AO' => 'Amigo',
      'AN' => 'Android Browser',
      'AY' => 'Anonyv Browser',
      '3A' => 'AOL Explorer',
      'AE' => 'AOL Desktop',
      'AD' => 'AOL Shield',
      'A4' => 'AOL Shield Pro',
      '2A' => 'Aplix',
      'A6' => 'AppBrowzer',
      '0A' => 'AppTec Secure Browser',
      'AP' => 'APUS Browser',
      'AR' => 'Arora',
      'AX' => 'Arctic Fox',
      'AV' => 'Amiga Voyager',
      'AW' => 'Amiga Aweb',
      'PN' => 'APN Browser',
      '6A' => 'Arachne',
      'RA' => 'Arc Search',
      'R5' => 'Armorfly Browser',
      'AQ' => 'ArtisBrowser',
      'AI' => 'Arvin',
      'AK' => 'Ask.com',
      'KA' => 'Ask Browser',
      'AU' => 'Asus Browser',
      'A0' => 'Atom',
      'AT' => 'Atomic Web Browser',
      'A2' => 'Atlas',
      'AS' => 'Avast Secure Browser',
      'VG' => 'AVG Secure Browser',
      'AC' => 'Avira Secure Browser',
      'A1' => 'AwoX',
      '7A' => 'Awesomium',
      '5B' => 'Basic Web Browser',
      'BA' => 'Beaker Browser',
      'BM' => 'Beamrise',
      'F7' => 'BF Browser',
      'BB' => 'BlackBerry Browser',
      '6B' => 'Bluefy',
      'H1' => 'BrowseHere',
      'B8' => 'Browser Hup Pro',
      'BD' => 'Baidu Browser',
      'BS' => 'Baidu Spark',
      'BG' => 'Bang',
      'B9' => 'Bangla Browser',
      'BI' => 'Basilisk',
      'BV' => 'Belva Browser',
      'B5' => 'Beyond Private Browser',
      'BE' => 'Beonex',
      'B2' => 'Berry Browser',
      'BT' => 'Bitchute Browser',
      '9B' => 'BizBrowser',
      'BC' => 'Black Browser',
      'BH' => 'BlackHawk',
      'Z1' => 'Blazer',
      'B0' => 'Bloket',
      'BJ' => 'Bunjalloo',
      'BL' => 'B-Line',
      'B6' => 'Black Lion Browser',
      'BU' => 'Blue Browser',
      'BO' => 'Bonsai',
      'BN' => 'Borealis Navigator',
      'BR' => 'Brave',
      'BK' => 'BriskBard',
      'K2' => 'BroKeep Browser',
      'B3' => 'Browspeed Browser',
      'BX' => 'BrowseX',
      'BZ' => 'Browzar',
      'B7' => 'Browlser',
      'BQ' => 'Browse Safe',
      'M9' => 'Browser Mini',
      '4B' => 'BrowsBit',
      'BY' => 'Biyubi',
      'BF' => 'Byffox',
      'B4' => 'BXE Browser',
      'CA' => 'Camino',
      '5C' => 'Catalyst',
      'XP' => 'Catsxp',
      '0C' => 'Cave Browser',
      'CL' => 'CCleaner',
      'C8' => 'CG Browser',
      'CJ' => 'ChanjetCloud',
      'C6' => 'Chedot',
      'C9' => 'Cherry Browser',
      'C0' => 'Centaury',
      'ZC' => 'Clario Browser',
      '9C' => 'Clear TV Browser',
      'CQ' => 'Cliqz',
      'CC' => 'Coc Coc',
      'C4' => 'CoolBrowser',
      'C2' => 'Colibri',
      '6C' => 'Columbus Browser',
      'XC' => 'Comet',
      'CD' => 'Comodo Dragon',
      'C1' => 'Coast',
      'CX' => 'Charon',
      'G0' => 'ChatGPT Atlas',
      'CE' => 'CM Browser',
      'C7' => 'CM Mini',
      'CF' => 'Chrome Frame',
      'HC' => 'Headless Chrome',
      'H0' => 'Headless Edge',
      'CH' => 'Chrome',
      'CI' => 'Chrome Mobile iOS',
      'CK' => 'Conkeror',
      'CM' => 'Chrome Mobile',
      '3C' => 'Chowbo',
      '7C' => 'Classilla',
      'CN' => 'CoolNovo',
      '4C' => 'Colom Browser',
      'CO' => 'CometBird',
      '2C' => 'Comfort Browser',
      'CB' => 'COS Browser',
      'CW' => 'Cornowser',
      'C3' => 'Chim Lac',
      'CP' => 'ChromePlus',
      'CR' => 'Chromium',
      'C5' => 'Chromium GOST',
      'CY' => 'Cyberfox',
      'CS' => 'Cheshire',
      '8C' => 'Cromite',
      'RC' => 'Crow Browser',
      'CT' => 'Crusta',
      'CG' => 'Craving Explorer',
      'CZ' => 'Crazy Browser',
      'CU' => 'Cunaguaro',
      'CV' => 'Chrome Webview',
      'YC' => 'CyBrowser',
      'DB' => 'dbrowser',
      'PD' => 'Peeps dBrowser',
      'DK' => 'Dark Web',
      'DP' => 'Dark Web Private',
      'D4' => 'DDU Browser',
      'D1' => 'Debuggable Browser',
      'DC' => 'Decentr',
      'DE' => 'Deepnet Explorer',
      'DG' => 'deg-degan',
      'DA' => 'Deledao',
      'DT' => 'Delta Browser',
      'D0' => 'Desi Browser',
      'DS' => 'DeskBrowse',
      'D3' => 'Dezor',
      'II' => 'Diigo Browser',
      'D2' => 'DoCoMo',
      'DF' => 'Dolphin',
      'DZ' => 'Dolphin Zero',
      'DO' => 'Dorado',
      'DR' => 'Dot Browser',
      'DL' => 'Dooble',
      'D8' => 'Doubao',
      'DI' => 'Dillo',
      'DU' => 'DUC Browser',
      'DD' => 'DuckDuckGo Privacy Browser',
      'E1' => 'East Browser',
      'EC' => 'Ecosia',
      'EW' => 'Edge WebView',
      'EV' => 'Every Browser',
      'EI' => 'Epic',
      'EL' => 'Elinks',
      'EN' => 'EinkBro',
      'EB' => 'Element Browser',
      'EE' => 'Elements Browser',
      'EO' => 'Eolie',
      'EX' => 'Explore Browser',
      'EZ' => 'eZ Browser',
      'E2' => 'EudoraWeb',
      'EU' => 'EUI Browser',
      'EP' => 'GNOME Web',
      'G1' => 'G Browser',
      'ES' => 'Espial TV Browser',
      'FG' => 'fGet',
      'FA' => 'Falkon',
      'FX' => 'Faux Browser',
      'F8' => 'Fire Browser',
      'F4' => 'Fiery Browser',
      'F1' => 'Firefox Mobile iOS',
      'FB' => 'Firebird',
      'FD' => 'Fluid',
      'FE' => 'Fennec',
      'FF' => 'Firefox',
      'FK' => 'Firefox Focus',
      'FY' => 'Firefox Reality',
      'FR' => 'Firefox Rocket',
      '1F' => 'Firefox Klar',
      'F0' => 'Float Browser',
      'FL' => 'Flock',
      'FP' => 'Floorp',
      'FO' => 'Flow',
      'F2' => 'Flow Browser',
      'FM' => 'Firefox Mobile',
      '3F' => 'FireSend Browser',
      'FW' => 'Fireweb',
      'FN' => 'Fireweb Navigator',
      'FH' => 'Flash Browser',
      'FS' => 'Flast',
      'F5' => 'Flyperlink',
      'F9' => 'FOSS Browser',
      'FU' => 'FreeU',
      'F6' => 'Freedom Browser',
      'FT' => 'Frost',
      'F3' => 'Frost+',
      'FI' => 'Fulldive',
      'GA' => 'Galeon',
      'G8' => 'Gener8',
      'GH' => 'Ghostery Privacy Browser',
      'GI' => 'GinxDroid Browser',
      'GB' => 'Glass Browser',
      'GD' => 'Godzilla Browser',
      'G3' => 'Good Browser',
      'GE' => 'Google Earth',
      'GP' => 'Google Earth Pro',
      'GO' => 'GOG Galaxy',
      'GR' => 'GoBrowser',
      'GK' => 'GoKu',
      'G2' => 'GO Browser',
      'RN' => 'GreenBrowser',
      'HW' => 'Habit Browser',
      'H7' => 'Halo Browser',
      'HB' => 'Harman Browser',
      'HS' => 'HasBrowser',
      'HA' => 'Hawk Turbo Browser',
      'HQ' => 'Hawk Quick Browser',
      'HE' => 'Helio',
      'HN' => 'Herond Browser',
      'HX' => 'Hexa Web Browser',
      'H8' => 'HeyTapBrowser',
      'HI' => 'Hi Browser',
      'HO' => 'hola! Browser',
      'H4' => 'Holla Web Browser',
      'H5' => 'HotBrowser',
      'HJ' => 'HotJava',
      'H6' => 'HONOR Browser',
      'HT' => 'HTC Browser',
      'HU' => 'Huawei Browser Mobile',
      'HP' => 'Huawei Browser',
      'HM' => 'Harmony 360 Browser',
      'H3' => 'HUB Browser',
      'IO' => 'iBrowser',
      'IS' => 'iBrowser Mini',
      'IB' => 'IBrowse',
      'I6' => 'iDesktop PC Browser',
      'IC' => 'iCab',
      'I2' => 'iCab Mobile',
      'I0' => 'iTop Private Browser',
      '0I' => 'Ifbrowser',
      '4I' => 'iNet Browser',
      'I1' => 'Iridium',
      'I3' => 'Iron Mobile',
      'I4' => 'IceCat',
      'ID' => 'IceDragon',
      'IV' => 'Isivioo',
      'I8' => 'IVVI Browser',
      'IW' => 'Iceweasel',
      '2I' => 'Impervious Browser',
      'N3' => 'Incognito Browser',
      'IN' => 'Inspect Browser',
      'I9' => 'Insta Browser',
      'IE' => 'Internet Explorer',
      'I7' => 'Internet Browser Secure',
      '5I' => 'Internet Webbrowser',
      '3I' => 'Intune Managed Browser',
      'I5' => 'Indian UC Mini Browser',
      'Z0' => 'InBrowser',
      'IG' => 'Involta Go',
      'IM' => 'IE Mobile',
      'IR' => 'Iron',
      'IL' => 'Island',
      'JB' => 'Japan Browser',
      'JS' => 'Jasmine',
      'JA' => 'JavaFX',
      'JL' => 'Jelly',
      'JI' => 'Jig Browser',
      'JP' => 'Jig Browser Plus',
      'JO' => 'JioSphere',
      'JZ' => 'JUZI Browser',
      'KB' => 'K.Browser',
      'KF' => 'Keepsafe Browser',
      'K7' => 'KeepSolid Browser',
      'KS' => 'Kids Safe Browser',
      'KI' => 'Kindle Browser',
      'KM' => 'K-meleon',
      'KJ' => 'K-Ninja',
      'KO' => 'Konqueror',
      'KP' => 'Kapiko',
      'KE' => 'Keyboard Browser',
      'KN' => 'Kinza',
      'K4' => 'Kitt',
      'KW' => 'Kiwi',
      'KD' => 'Kode Browser',
      'KU' => 'KUN',
      'KT' => 'KUTO Mini Browser',
      'KY' => 'Kylo',
      'KZ' => 'Kazehakase',
      'LB' => 'Cheetah Browser',
      'LD' => 'Ladybird',
      'LA' => 'Lagatos Browser',
      'GN' => 'Legan Browser',
      'LM' => 'Lemur Browser',
      'LR' => 'Lexi Browser',
      'LV' => 'Lenovo Browser',
      'LF' => 'LieBaoFast',
      'LG' => 'LG Browser',
      'LH' => 'Light',
      'LP' => 'Lightpanda',
      'L4' => 'Lightning Browser Plus',
      'L1' => 'Lilo',
      'LI' => 'Links',
      'RI' => 'Liri Browser',
      'LC' => 'LogicUI TV Browser',
      'IF' => 'Lolifox',
      'L3' => 'Lotus',
      'LO' => 'Lovense Browser',
      'LT' => 'LT Browser',
      'LU' => 'LuaKit',
      'LJ' => 'LUJO TV Browser',
      'LL' => 'Lulumi',
      'LS' => 'Lunascape',
      'LN' => 'Lunascape Lite',
      'LX' => 'Lynx',
      'L2' => 'Lynket Browser',
      'MD' => 'Mandarin',
      'MP' => 'Maple',
      'M5' => 'MarsLab Web Browser',
      'M7' => 'MaxBrowser',
      'M1' => 'mCent',
      'MB' => 'MicroB',
      'MC' => 'NCSA Mosaic',
      'MZ' => 'Meizu Browser',
      'ME' => 'Mercury',
      'M2' => 'Me Browser',
      'MF' => 'Mobile Safari',
      'MI' => 'Midori',
      'M3' => 'Midori Lite',
      'M6' => 'MixerBox AI',
      'MO' => 'Mobicip',
      'MU' => 'Mi Browser',
      'MS' => 'Mobile Silk',
      'MK' => 'Mogok Browser',
      'M8' => 'Motorola Internet Browser',
      'MN' => 'Minimo',
      'MT' => 'Mint Browser',
      'MX' => 'Maxthon',
      'M4' => 'MaxTube Browser',
      'MA' => 'Maelstrom',
      '3M' => 'Mises',
      'MM' => 'Mmx Browser',
      '4M' => 'Mullvad Browser',
      'NM' => 'MxNitro',
      'MY' => 'Mypal',
      'M0' => 'MySudo',
      'MR' => 'Monument Browser',
      'MW' => 'MAUI WAP Browser',
      'N7' => 'Naenara Browser',
      'NW' => 'Navigateur Web',
      'NK' => 'Naked Browser',
      'NA' => 'Naked Browser Pro',
      '2N' => 'Neuro Browser',
      'NR' => 'NFS Browser',
      'N5' => 'Ninetails',
      'NB' => 'Nokia Browser',
      'NO' => 'Nokia OSS Browser',
      'NV' => 'Nokia Ovi Browser',
      'N2' => 'Norton Private Browser',
      'NX' => 'Nox Browser',
      'N1' => 'NOMone VR Browser',
      'N6' => 'Nook Browser',
      'NE' => 'NetSurf',
      'NF' => 'NetFront',
      'NL' => 'NetFront Life',
      'NP' => 'NetPositive',
      'NS' => 'Netscape',
      'WR' => 'NextWord Browser',
      'N8' => 'Ninesky',
      '3N' => 'Nintendo Browser',
      'NT' => 'NTENT Browser',
      'NU' => 'Nuanti Meta',
      'NI' => 'Nuviu',
      'O9' => 'Ocean Browser',
      'OC' => 'Oculus Browser',
      'O6' => 'Odd Browser',
      'O1' => 'Opera Mini iOS',
      'OB' => 'Obigo',
      'O2' => 'Odin',
      '2O' => 'Odin Browser',
      'H2' => 'OceanHero',
      'OD' => 'Odyssey Web Browser',
      'OF' => 'Off By One',
      'O5' => 'Office Browser',
      'HH' => 'OhHai Browser',
      'OL' => 'OnBrowser Lite',
      'OE' => 'ONE Browser',
      'N4' => 'Onion Browser',
      '1N' => 'ONIONBrowser',
      '6O' => 'Opera Air',
      'Y1' => 'Opera Crypto',
      'OX' => 'Opera GX',
      'OG' => 'Opera Neon',
      'OH' => 'Opera Devices',
      'OI' => 'Opera Mini',
      'OM' => 'Opera Mobile',
      'OP' => 'Opera',
      'ON' => 'Opera Next',
      'OO' => 'Opera Touch',
      'OU' => 'Orbitum',
      'OA' => 'Orca',
      'OS' => 'Ordissimo',
      'OR' => 'Oregano',
      'O0' => 'Origin In-Game Overlay',
      'OY' => 'Origyn Web Browser',
      'O8' => 'OrNET Browser',
      'OV' => 'Openwave Mobile Browser',
      'O3' => 'OpenFin',
      'O4' => 'Open Browser',
      '4U' => 'Open Browser 4U',
      '5G' => 'Open Browser fast 5G',
      '5O' => 'Open Browser Lite',
      'O7' => 'Open TV Browser',
      'OW' => 'OmniWeb',
      'OT' => 'Otter Browser',
      '4O' => 'Owl Browser',
      'JR' => 'OJR Browser',
      'PL' => 'Palm Blazer',
      'PM' => 'Pale Moon',
      'PY' => 'Polypane',
      'PZ' => 'Panda Browser',
      '8P' => 'Prism',
      'PP' => 'Oppo Browser',
      'P6' => 'Opus Browser',
      'PR' => 'Palm Pre',
      '2E' => 'Pocket Internet Explorer',
      '7I' => 'Puffin Cloud Browser',
      '6I' => 'Puffin Incognito Browser',
      'PU' => 'Puffin Secure Browser',
      '2P' => 'Puffin Web Browser',
      'PW' => 'Palm WebPro',
      'PA' => 'Palmscape',
      'P7' => 'Pawxy',
      '0P' => 'Peach Browser',
      'PE' => 'Perfect Browser',
      'K6' => 'Perk',
      'P1' => 'Phantom.me',
      'PH' => 'Phantom Browser',
      'PX' => 'Phoenix',
      'PB' => 'Phoenix Browser',
      '5P' => 'Photon',
      'N9' => 'Pintar Browser',
      'P9' => 'PirateBrowser',
      'P8' => 'PICO Browser',
      'PF' => 'PlayFree Browser',
      'PK' => 'PocketBook Browser',
      'PO' => 'Polaris',
      'PT' => 'Polarity',
      'LY' => 'PolyBrowser',
      'PQ' => 'Power Browser',
      '9P' => 'Presearch',
      'BP' => 'Privacy Browser',
      'PI' => 'PrivacyWall',
      'P4' => 'Privacy Explorer Fast Safe',
      'X5' => 'Cloak Private Browser',
      'P3' => 'Private Internet Browser',
      'PG' => 'PrivateBrowsing',
      'P5' => 'Proxy Browser',
      '7P' => 'Proxyium',
      '6P' => 'Proxynet',
      '2F' => 'ProxyFox',
      '2M' => 'ProxyMax',
      'P2' => 'Pi Browser',
      'P0' => 'PronHub Browser',
      'PC' => 'PSI Secure Browser',
      'RW' => 'Reqwireless WebViewer',
      'RO' => 'Roccat',
      'PS' => 'Microsoft Edge',
      'QA' => 'Qazweb',
      'QI' => 'Qiyu',
      'QJ' => 'QJY TV Browser',
      'Q3' => 'Qmamu',
      'Q8' => 'Quiche Browser',
      'Q4' => 'Quick Search TV',
      'Q2' => 'QQ Browser Lite',
      'Q1' => 'QQ Browser Mini',
      'QQ' => 'QQ Browser',
      'QS' => 'Quick Browser',
      'QT' => 'Qutebrowser',
      'QU' => 'Quark',
      'Q6' => 'QuarkPC',
      'Q7' => 'Quetta',
      'QZ' => 'QupZilla',
      'QM' => 'Qwant Mobile',
      'Q5' => 'QtWeb',
      'QW' => 'QtWebEngine',
      'R3' => 'Rakuten Browser',
      'R4' => 'Rakuten Web Search',
      'R2' => 'Raspbian Chromium',
      'R6' => 'Ray',
      'RT' => 'RCA Tor Explorer',
      'RE' => 'Realme Browser',
      'RK' => 'Rekonq',
      'RM' => 'RockMelt',
      'RB' => 'Roku Browser',
      'SB' => 'Samsung Browser',
      '3L' => 'Samsung Browser Lite',
      'SA' => 'Sailfish Browser',
      'R0' => 'SberBrowser',
      'S8' => 'Seewo Browser',
      'SC' => 'SEMC-Browser',
      'SE' => 'Sogou Explorer',
      'SO' => 'Sogou Mobile Browser',
      'RF' => 'SOTI Surf',
      '2S' => 'Soul Browser',
      'T0' => 'Soundy Browser',
      'SF' => 'Safari',
      'PV' => 'Safari Technology Preview',
      'S5' => 'Safe Exam Browser',
      'D5' => 'SafeBrowser',
      'SW' => 'SalamWeb',
      'VN' => 'Savannah Browser',
      'SD' => 'SavySoda',
      'S9' => 'Secure Browser',
      'SV' => 'SFive',
      'SH' => 'Shiira',
      'K1' => 'Sidekick',
      'S1' => 'SimpleBrowser',
      '3S' => 'SilverMob US',
      'ZB' => 'Singlebox',
      'SY' => 'Sizzy',
      'K3' => 'Skye',
      'SK' => 'Skyfire',
      'KL' => 'SkyLeap',
      'SJ' => 'Seekee',
      'SS' => 'Seraphic Sraf',
      'KK' => 'SiteKiosk',
      'SL' => 'Sleipnir',
      '8B' => 'SlimBoat',
      'S6' => 'Slimjet',
      'S7' => 'SP Browser',
      '9S' => 'Sony Small Browser',
      '8S' => 'Secure Private Browser',
      'X2' => 'SecureX',
      'T1' => 'Stampy Browser',
      '7S' => '7Star',
      'SQ' => 'Smart Browser',
      '6S' => 'Smart Search & Web Browser',
      'LE' => 'Smart Lenovo Browser',
      'OZ' => 'Smooz',
      'SM' => 'Snap Browser',
      'SN' => 'Snowshoe',
      'K5' => 'Spark',
      'B1' => 'Spectre Browser',
      'S2' => 'Splash',
      'SI' => 'Sputnik Browser',
      'SR' => 'Sunrise',
      '0S' => 'Sunflower Browser',
      'SP' => 'SuperBird',
      'SU' => 'Super Fast Browser',
      '5S' => 'SuperFast Browser',
      'HR' => 'Sushi Browser',
      'S3' => 'surf',
      '4S' => 'Surf Browser',
      'RY' => 'Surfy Browser',
      '38' => 'Stadium',
      'SG' => 'Stargon',
      'T6' => 'Startpage',
      'S0' => 'START Internet Browser',
      'YS' => 'Stay Browser',
      '5A' => 'Stealth Browser',
      'S4' => 'Steam In-Game Overlay',
      'ST' => 'Streamy',
      'SX' => 'Swiftfox',
      'W7' => 'Swiftweasel',
      'SZ' => 'Seznam Browser',
      'W1' => 'Sweet Browser',
      '2X' => 'SX Browser',
      'TP' => 'T+Browser',
      'TR' => 'T-Browser',
      'TO' => 't-online.de Browser',
      'TT' => 'TalkTo',
      'TA' => 'Tao Browser',
      'T2' => 'tararia',
      'TH' => 'Thor',
      '1T' => 'Tor Browser',
      'T7' => 'Teak Browser',
      'TF' => 'TenFourFox',
      'TB' => 'Tenta Browser',
      'TE' => 'Tesla Browser',
      'TZ' => 'Tizen Browser',
      'T5' => 'Tincat Browser',
      'TI' => 'Tint Browser',
      'TL' => 'TrueLocation Browser',
      'TC' => 'TUC Mini Browser',
      'TK' => 'TUSK',
      'TU' => 'Tungsten',
      'TG' => 'ToGate',
      'T3' => 'Total Browser',
      'TQ' => 'TQ Browser',
      'TS' => 'TweakStyle',
      'TV' => 'TV Bro',
      'T4' => 'TV-Browser Internet',
      'U0' => 'U Browser',
      'UB' => 'UBrowser',
      'UC' => 'UC Browser',
      'UH' => 'UC Browser HD',
      'UM' => 'UC Browser Mini',
      'UT' => 'UC Browser Turbo',
      'UI' => 'Ui Browser Mini',
      'UP' => 'UPhone Browser',
      'UR' => 'UR Browser',
      'UZ' => 'Uzbl',
      'UE' => 'Ume Browser',
      'V0' => 'vBrowser',
      'VA' => 'Vast Browser',
      'VQ' => 'VC Browser Mini Pro',
      'V3' => 'VD Browser',
      'VR' => 'Veera',
      'VE' => 'Venus Browser',
      'WD' => 'Vewd Browser',
      'V5' => 'VibeMate',
      'NQ' => 'Nova Browser',
      'N0' => 'Nova Video Downloader Pro',
      'VS' => 'Viasat Browser',
      'VI' => 'Vivaldi',
      'V7' => 'Vivaldi Mobile iOS',
      'VV' => 'vivo Browser',
      'V2' => 'Vivid Browser Mini',
      'VB' => 'Vision Mobile Browser',
      'V4' => 'Vertex Surf',
      'VM' => 'VMware AirWatch',
      'V6' => 'VMS Mosaic',
      'VK' => 'Vonkeror',
      'VU' => 'Vuhuv',
      'WI' => 'Wear Internet Browser',
      'WP' => 'Web Explorer',
      'W3' => 'Web Browser & Explorer',
      'W5' => 'Webian Shell',
      'W4' => 'WebDiscover',
      'WE' => 'WebPositive',
      'W6' => 'Weltweitimnetz Browser',
      'WX' => 'Wexond',
      'WF' => 'Waterfox',
      'WB' => 'Wave Browser',
      'WA' => 'Wavebox',
      'WH' => 'Whale Browser',
      'W2' => 'Whale TV Browser',
      'WO' => 'wOSBrowser',
      '3W' => 'w3m',
      'WT' => 'WeTab Browser',
      '1W' => 'World Browser',
      'WL' => 'Wolvic',
      'WK' => 'Wukong Browser',
      'WY' => 'Wyzo',
      'YG' => 'YAGI',
      'YJ' => 'Yahoo! Japan Browser',
      'YA' => 'Yandex Browser',
      'Y4' => 'Yandex Browser Corp',
      'YL' => 'Yandex Browser Lite',
      'YN' => 'Yaani Browser',
      'Y2' => 'Yo Browser',
      'YB' => 'Yolo Browser',
      'YO' => 'YouCare',
      'Y3' => 'YouBrowser',
      'YZ' => 'Yuzu Browser',
      'XR' => 'xBrowser',
      'X3' => 'MMBOX XBrowser',
      'XB' => 'X Browser Lite',
      'X0' => 'X-VPN',
      'X1' => 'xBrowser Pro Super Fast',
      'XN' => 'XNX Browser',
      'X6' => 'XPlay Browser',
      'XT' => 'XtremeCast',
      'XS' => 'xStand',
      'XI' => 'Xiino',
      'X4' => 'XnBrowse',
      'XO' => 'Xooloo Internet',
      'XV' => 'Xvast',
      'ZE' => 'Zetakey',
      'ZV' => 'Zvu',
      'ZI' => 'Zirco Browser',
      'ZR' => 'Zordo Browser',
      'ZT' => 'ZTE Browser'
    }.freeze

    # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/Client/Browser.php
    MOBILE_ONLY_BROWSERS = Set.new(
      %w[
        36 AH AI BL C1 C4 CB CW DB 3M
        DT EU EZ FK FM FR FX GH GI GR
        HA HU IV JB KD M1 MF MN MZ NX
        OC OI OM OZ 2P PI PE QU RE S0
        S7 SA 0I SG SK ST SU T1 UH UM
        UT VE VV WI WP YN IO IS HQ RW
        HI PN BW YO PK MR AP AK UI SD
        VN 4S RF LR SQ BV L1 F0 KS V0
        C8 AZ MM BT N0 P0 F3 DU D0 P1
        O4 XO U0 B0 VA X0 A5 X1 18 B5
        B6 TC A6 2X F4 YG WR NA DM 1M
        A7 XN XT XB W1 HT B7 B9 T0 I8
        O6 P7 O8 4B A8 P8 1W EV Z0 I9
        V4 H4 M5 0S 0C ZR D6 F6 P3 FT
        A9 X2 NI FG TH N3 GD O9 Q3 F7
        K2 N4 P5 H5 V3 G2 BG OL II TL
        M6 Y3 M7 GN JR IG HW 4O OU 5P
        KE 5A TT 6P G3 7P VU F8 L4 DK
        DP KL K4 N6 KU WK M8 UP ZT 9P
        N8 VR N9 M9 F9 0P 0A 2F 2M K7
        1N 8A H7 X3 X4 5O 6I 7I X5 3P
        2E T5 2N SJ X6 SM AY BQ BC NQ
        VQ KA YS D4 PZ V7 D5 M0 Q8 T6
        37 38 FI
      ]
    ).freeze

    # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/Client/Browser.php
    CLIENT_HINT_MAPPING = {
      'Chrome' => ['Google Chrome'],
      'Chrome Webview' => ['Android WebView'],
      'DuckDuckGo Privacy Browser' => ['DuckDuckGo'],
      'Edge WebView' => ['Microsoft Edge WebView2'],
      'Mi Browser' => ['Miui Browser', 'XiaoMiBrowser'],
      'Microsoft Edge' => ['Edge'],
      'Norton Private Browser' => ['Norton Secure Browser'],
      'Opera GX' => ['Opera GX Android'],
      'Opera Mini' => ['Opera Mini Android'],
      'Puffin Cloud Browser' => ['Puffin'],
      'Vewd Browser' => ['Vewd Core'],
      'Yandex Browser' => ['YaSearchBrowser']
    }.freeze

    DOWNCASED_BROWSERS = AVAILABLE_BROWSERS.each_with_object({}) do |(short, name), h|
      h[name.downcase] ||= short
    end.freeze

    # X-Requested-With app ids of browsers
    BROWSER_HINTS = YAML.load_file(File.join(ROOT, 'regexes', 'client', 'hints', 'browsers.yml')).freeze

    # Client hint brands that are engines rather than browsers
    ENGINE_BRANDS = ['', 'Chrome', 'Chromium', 'Microsoft Edge'].freeze

    # Browsers whose version is taken from the user agent rather than client hints
    USER_AGENT_VERSION_BROWSERS = %w[A0 AL HP JR MU OM OP VR].freeze

    # Chromium based browsers that client hints may report as Chromium or Chrome Webview
    CHROMIUM_BROWSERS = %w[CR CV AN CM].freeze

    class << self
      def short_name(name)
        DOWNCASED_BROWSERS[name.downcase]
      end

      def mobile_only_browser?(name)
        MOBILE_ONLY_BROWSERS.include?(name) || MOBILE_ONLY_BROWSERS.include?(AVAILABLE_BROWSERS.key(name))
      end
    end

    # { name:, short_name:, version: } of the detected browser, or nil
    # rubocop:disable Metrics/AbcSize, Metrics/CyclomaticComplexity
    # rubocop:disable Metrics/MethodLength, Metrics/PerceivedComplexity
    def parse
      from_hints = browser_from_client_hints
      from_agent = browser_from_user_agent

      # use client hints in favor of user agent data if possible
      if !from_hints[:name].empty? && !from_hints[:version].empty?
        name = from_hints[:name]
        version = from_hints[:version]
        short = from_hints[:short_name]

        # If the version reported from the client hints is YYYY or YYYY.MM (e.g., 2022 or 2022.04),
        # then it is the Iridium browser
        # https://iridiumbrowser.de/news/
        if version.match?(/\A202[0-4]/)
          name = 'Iridium'
          short = 'I1'
        end

        # https://bbs.360.cn/thread-16096544-1-1.html
        if version.start_with?('15') && from_agent[:version].start_with?('114')
          name = '360 Secure Browser'
          short = '3B'
        end

        # If client hints report the following browsers, we use the version from useragent
        if !from_agent[:version].empty? && USER_AGENT_VERSION_BROWSERS.include?(short)
          version = from_agent[:version]
        end

        # If client hints report Chromium, but user agent detects a Chromium based browser, we favor this instead
        if ['Chromium', 'Chrome Webview'].include?(name) && !from_agent[:name].empty? &&
           !CHROMIUM_BROWSERS.include?(from_agent[:short_name])
          name = from_agent[:name]
          short = from_agent[:short_name]

          if from_agent[:version].to_i != version.to_i || VersionCompare.compare(version, from_agent[:version]) <= 0
            version = from_agent[:version]
          end
        end

        # Fix mobile browser names e.g. Chrome => Chrome Mobile
        if "#{name} Mobile" == from_agent[:name]
          name = from_agent[:name]
          short = from_agent[:short_name]
        end

        # In case the user agent reports a more detailed version, we try to use this instead
        if !from_agent[:version].empty? && from_agent[:version].start_with?(version) &&
           VersionCompare.compare(version, from_agent[:version]).negative?
          version = from_agent[:version]
        end

        version = '' if name == 'DuckDuckGo Privacy Browser'
      else
        name = from_agent[:name]
        version = from_agent[:version]
        short = from_agent[:short_name]
      end

      app_name = BROWSER_HINTS[client_hint.app]
      if app_name && name != app_name
        name = app_name
        version = ''
        short = self.class.short_name(name)
      end

      return if name.empty? || user_agent.match?(/Cypress|PhantomJS/)

      { name: name, short_name: short, version: version }
    end
    # rubocop:enable Metrics/MethodLength, Metrics/PerceivedComplexity
    # rubocop:enable Metrics/AbcSize, Metrics/CyclomaticComplexity

    private

    # The browser that can be safely detected from client hints
    def browser_from_client_hints
      name = version = short = ''

      client_hint.brand_list.each do |brand, brand_version|
        brand = apply_client_hint_mapping(brand, CLIENT_HINT_MAPPING)

        AVAILABLE_BROWSERS.each do |browser_short, browser_name|
          next unless fuzzy_compare(brand, browser_name) ||
                      fuzzy_compare("#{brand} Browser", browser_name) ||
                      fuzzy_compare(brand, "#{browser_name} Browser")
          break if name == 'Chrome' && browser_name == 'Chromium'

          name = browser_name
          short = browser_short
          version = brand_version.to_s
          break
        end

        # If we detected a brand, that is not an engine, we will use it, otherwise we will look further
        break unless ENGINE_BRANDS.include?(name)
      end

      version = client_hint.ua_full_version unless client_hint.ua_full_version.empty?

      { name: name, short_name: short, version: build_version(version, []) }
    end

    # The browser that can be detected from the user agent
    def browser_from_user_agent
      regex, match = first_match(regexes, self.class.name)
      return { name: '', short_name: '', version: '' } unless regex

      name = build_by_match(regex[:name], match)
      { name: name, short_name: self.class.short_name(name), version: build_version(regex[:version], match) }
    end

    def filenames
      ['client/browsers.yml']
    end
  end
end
