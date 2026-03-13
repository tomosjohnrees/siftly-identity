# frozen_string_literal: true

require_relative "test_helper"

IdentityRecord = Struct.new(:name, :email)

class SiftlyIdentityTest < Minitest::Test
  def test_garbage_name_filter_flags_malformed_names
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :garbage_name
    end

    result = Siftly.check(value: "J0hn!!!!111", attribute: :name)

    assert result.spam?
    assert_includes result.matches.first.metadata[:signals], :many_digits
  end

  def test_name_email_mismatch_filter_uses_record_fields
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :name_email_mismatch
    end

    record = IdentityRecord.new("Alice Walker", "sales9999@example.com")
    result = Siftly.check(value: record.email, attribute: :email, record: record)

    assert result.spam?
    assert_equal [:name_email_mismatch], result.matches.map(&:filter)
  end

  def test_message_repeats_contact_details_filter_detects_repeated_points
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :message_repeats_contact_details
    end

    message = "Email me at spam@example.com or spam@example.com. Visit https://bad.example too."
    result = Siftly.check(value: message, attribute: :message)

    assert result.spam?
    assert_includes result.matches.first.metadata[:repeated].keys, "spam@example.com"
  end

  def test_message_repeats_contact_details_filter_detects_repeated_urls_without_uri_extract
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :message_repeats_contact_details
    end

    message = "Visit https://bad.example/path, then visit https://bad.example/path!"
    result = Siftly.check(value: message, attribute: :message)

    assert result.spam?
    assert_includes result.matches.first.metadata[:repeated].keys, "https://bad.example/path"
  end
end
