# frozen_string_literal: true

require "siftly"

require_relative "identity/version"
require_relative "identity/helpers"
require_relative "identity/garbage_name_filter"
require_relative "identity/name_email_mismatch_filter"
require_relative "identity/message_repeats_contact_details_filter"

module Siftly
  module Identity
    FILTERS = [
      GarbageNameFilter,
      NameEmailMismatchFilter,
      MessageRepeatsContactDetailsFilter
    ].freeze

    def self.register!
      FILTERS.each do |filter|
        Siftly::Registry.register(filter, replace: true, metadata: { plugin: :identity })
      end
    end
  end
end

Siftly::Identity.register!
