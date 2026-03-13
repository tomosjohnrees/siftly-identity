# frozen_string_literal: true

module Siftly
  module Identity
    module Helpers
      module_function

      def fetch_field(record, context, name)
        return context[name] if context.key?(name)
        return unless record&.respond_to?(name)

        record.public_send(name)
      end

      def resolve_name(value, attribute, record, context)
        attribute.to_sym == :name ? value : fetch_field(record, context, :name)
      end

      def resolve_email(value, attribute, record, context)
        attribute.to_sym == :email ? value : fetch_field(record, context, :email)
      end

      def resolve_message(value, attribute, record, context)
        attribute.to_sym == :message ? value : fetch_field(record, context, :message)
      end

      def tokenize_name(name)
        name.to_s.downcase.scan(/[a-z]+/).reject { |token| token.length < 2 }
      end
    end
  end
end
