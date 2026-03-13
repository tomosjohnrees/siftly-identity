# frozen_string_literal: true

module Siftly
  module Identity
    class NameEmailMismatchFilter < Siftly::Filter
      register_as :name_email_mismatch

      DEFAULT_GENERIC_LOCALPARTS = %w[contact hello info marketing sales support team user].freeze

      def call(value:, attribute: nil, record: nil, context: {})
        name = Helpers.resolve_name(value, attribute, record, context).to_s
        email = Helpers.resolve_email(value, attribute, record, context).to_s.downcase
        localpart = email.split("@", 2).first.to_s
        name_tokens = Helpers.tokenize_name(name)
        overlap = name_tokens.select { |token| localpart.include?(token) }
        generic_localparts = Array(config.fetch(:generic_localparts, DEFAULT_GENERIC_LOCALPARTS))
        generic = generic_localparts.include?(localpart)
        digit_heavy = localpart.count("0-9") >= config.fetch(:min_digits, 4).to_i
        matched = name_tokens.length >= 2 && overlap.empty? && (generic || digit_heavy)

        result(
          matched: matched,
          score: matched ? config.fetch(:weight, 0.55).to_f : 0.0,
          reason: matched ? "Name and email localpart look unrelated" : nil,
          metadata: { name_tokens: name_tokens, localpart: localpart, overlap: overlap, generic: generic, digit_heavy: digit_heavy }
        )
      end
    end
  end
end
