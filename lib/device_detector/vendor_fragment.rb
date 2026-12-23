# frozen_string_literal: true

class DeviceDetector
  # Brand from vendor fragments, e.g. 'MAAR' for Acer
  # https://github.com/matomo-org/device-detector/blob/aa4f41b77058f32c19237d36b727f487a7f8c91b/Parser/VendorFragment.php
  class VendorFragment < Parser
    def name
      regex_meta[:regex_name]
    end

    private

    def filenames
      ['vendorfragments.yml']
    end

    def parse_regexes(path, raw_regexes)
      raw_regexes.each { |meta| meta[:regex] = "#{meta[:regex]}[^a-z0-9]+" }
      super
    end
  end
end
