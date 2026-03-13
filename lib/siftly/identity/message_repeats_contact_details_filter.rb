# frozen_string_literal: true

module Siftly
  module Identity
    class MessageRepeatsContactDetailsFilter < Siftly::Filter
      URL_PATTERN = %r{\bhttps?://[^\s<>()]+}i
      TRAILING_URL_PUNCTUATION = /[.,!?;:]+\z/

      register_as :message_repeats_contact_details

      def call(value:, attribute: nil, record: nil, context: {})
        message = Helpers.resolve_message(value, attribute, record, context).to_s
        contact_points = extract_contact_points(message)
        tally = contact_points.each_with_object({}) do |entry, counts|
          counts[entry] = counts.fetch(entry, 0) + 1
        end
        repeated = tally.select { |_entry, count| count >= config.fetch(:repeat_threshold, 2).to_i }
        total_threshold = config.fetch(:max_contact_points, 3).to_i
        matched = repeated.any? || contact_points.length >= total_threshold

        result(
          matched: matched,
          score: matched ? config.fetch(:weight, 0.5).to_f : 0.0,
          reason: matched ? "Message repeats contact details unusually often" : nil,
          metadata: { contact_points: contact_points, repeated: repeated, attribute: attribute, context_keys: context.keys }
        )
      end

      private

      def extract_contact_points(message)
        emails = message.scan(/\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b/i)
        urls = message.scan(URL_PATTERN).map { |url| url.sub(TRAILING_URL_PUNCTUATION, "") }
        phones = message.scan(/\+?\d[\d\s().-]{6,}\d/)
        emails + urls + phones
      end
    end
  end
end
