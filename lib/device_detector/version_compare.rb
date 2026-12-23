# frozen_string_literal: true

class DeviceDetector
  # Port of PHP's version_compare(), which Matomo uses to compare browser, OS
  # and engine versions. Unlike Gem::Version it accepts any string, and
  # '1.0' sorts before '1.0.0'.
  # https://github.com/php/php-src/blob/master/ext/standard/versioning.c
  module VersionCompare
    SPECIAL_FORMS = [
      ['dev', 0], ['alpha', 1], ['a', 1], ['beta', 2], ['b', 2],
      ['RC', 3], ['rc', 3], ['#', 4], ['pl', 5], ['p', 5]
    ].freeze

    NUMBER = '#N#'

    module_function

    # Returns -1, 0 or 1 like PHP's version_compare($a, $b).
    def compare(version1, version2)
      version1 = version1.to_s
      version2 = version2.to_s
      return 0 if version1.empty? && version2.empty?
      return version1.empty? ? -1 : 1 if version1.empty? || version2.empty?

      parts1 = canonicalize(version1).split('.', -1)
      parts2 = canonicalize(version2).split('.', -1)

      parts1.zip(parts2).first([parts1.size, parts2.size].min).each do |part1, part2|
        result = compare_parts(part1, part2)
        return result unless result.zero?
      end

      compare_remainder(parts1, parts2)
    end

    def compare_parts(part1, part2)
      digit1 = digit?(part1)
      digit2 = digit?(part2)
      if digit1 && digit2
        part1.to_i <=> part2.to_i
      elsif !digit1 && !digit2
        compare_special_forms(part1, part2)
      elsif digit1
        compare_special_forms(NUMBER, part2)
      else
        compare_special_forms(part1, NUMBER)
      end
    end

    def compare_remainder(parts1, parts2)
      if parts1.size > parts2.size
        rest = parts1.drop(parts2.size).join('.')
        digit?(rest) ? 1 : compare(rest, NUMBER)
      elsif parts2.size > parts1.size
        rest = parts2.drop(parts1.size).join('.')
        digit?(rest) ? -1 : compare(NUMBER, rest)
      else
        0
      end
    end

    def compare_special_forms(form1, form2)
      special_form_order(form1) <=> special_form_order(form2)
    end

    def special_form_order(form)
      SPECIAL_FORMS.find { |name, _| form.start_with?(name) }&.last || -1
    end

    def digit?(part)
      part.match?(/\A\d/)
    end

    # Inserts '.' between digit and non-digit runs and replaces separators,
    # e.g. '1.0rc1' => '1.0.rc.1', '1-2_3' => '1.2.3'.
    def canonicalize(version)
      return version if version.start_with?('#')

      chars = version.chars
      result = +chars.first
      chars.each_cons(2) do |previous, char|
        if '-_+'.include?(char)
          result << '.' unless result.end_with?('.')
        elsif (non_digit?(previous) && char.match?(/\d/)) || (previous.match?(/\d/) && non_digit?(char))
          result << '.' unless result.end_with?('.')
          result << char
        elsif !char.match?(/[[:alnum:]]/)
          result << '.' unless result.end_with?('.')
        else
          result << char
        end
      end
      result
    end

    def non_digit?(char)
      !char.match?(/\d/) && char != '.'
    end
  end
end
