# frozen_string_literal: true

module Siftly
  module Identity
    class GarbageNameFilter < Siftly::Filter
      register_as :garbage_name

      def call(value:, attribute: nil, record: nil, context: {})
        name = Helpers.resolve_name(value, attribute, record, context).to_s.strip
        signals = []

        signals << :contains_url if name.match?(%r{https?://}i)
        signals << :contains_email if name.include?("@")
        signals << :many_digits if digit_ratio(name) >= config.fetch(:max_digit_ratio, 0.2).to_f
        signals << :repeated_characters if longest_char_run(name) >= config.fetch(:max_repeated_char_run, 4).to_i
        signals << :too_few_letters if name.scan(/[a-z]/i).length < config.fetch(:min_letters, 3).to_i

        matched = signals.any?

        result(
          matched: matched,
          score: matched ? signals.length * config.fetch(:weight, 0.25).to_f : 0.0,
          reason: matched ? "Name field looks synthetic or malformed" : nil,
          metadata: { name: name, signals: signals, attribute: attribute, context_keys: context.keys }
        )
      end

      private

      def digit_ratio(name)
        return 0.0 if name.empty?

        name.count("0-9").to_f / name.length
      end

      def longest_char_run(name)
        name.chars.chunk_while { |left, right| left == right }.map(&:length).max.to_i
      end
    end
  end
end
