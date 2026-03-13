# Siftly::Identity

`siftly-identity` checks whether related fields look like they came from the same human. Use it when you have names, emails, and messages that should agree with each other.

## Installation

```ruby
gem "siftly"
gem "siftly-identity"
```

```ruby
require "siftly"
require "siftly/identity"
```

Requiring the gem registers its filters. It does not enable them.

## What This Gem Registers

- `:garbage_name`
- `:name_email_mismatch`
- `:message_repeats_contact_details`

These filters become more useful when you pass `record:` or `context:` so they can inspect sibling fields.

## Quick Start

```ruby
Siftly.configure do |config|
  config.aggregator = :score
  config.threshold = 0.8

  config.use :garbage_name
  config.use :name_email_mismatch
  config.use :message_repeats_contact_details
end

record = OpenStruct.new(
  name: "Alice Walker",
  email: "sales9999@example.com",
  message: "Email me at spam@example.com or spam@example.com. Visit https://bad.example too."
)

email_result = Siftly.check(value: record.email, attribute: :email, record: record)
message_result = Siftly.check(value: record.message, attribute: :message, record: record)
```

## Runtime Contract

Field resolution order:

- `name`: `context[:name]`, then `record.name`, unless `attribute == :name`, in which case `value:` is used
- `email`: `context[:email]`, then `record.email`, unless `attribute == :email`
- `message`: `context[:message]`, then `record.message`, unless `attribute == :message`

That matters. If you enable a filter on an attribute that does not provide the sibling field it expects, the filter may become useless or misleading.

## Filter Reference

### `:garbage_name`

Use this on name fields or on checks where you know `name` is available through `record:` or `context:`.

It matches when any signal fires:

- name contains a URL
- name contains an email address
- digit ratio is at least `max_digit_ratio`
- longest repeated character run is at least `max_repeated_char_run`
- total letter count is less than `min_letters`

Default behavior:

- `max_digit_ratio` = `0.2`
- `max_repeated_char_run` = `4`
- `min_letters` = `3`
- score = `signal_count * weight`
- `weight` = `0.25`

Important behavior:

- this filter will treat a missing name as empty text
- empty text triggers the `too_few_letters` signal
- in plain English: if you run this filter where no name is available, you are documenting your own mistake

### `:name_email_mismatch`

Use this when you have both a real name and an email address.

It matches when all conditions are true:

- the name produces at least two alphabetic tokens
- none of those tokens appears in the email localpart
- and the localpart is either generic or digit-heavy

Default behavior:

- generic localparts include `contact`, `hello`, `info`, `marketing`, `sales`, `support`, `team`, and `user`
- `min_digits` = `4`
- score = `weight`
- `weight` = `0.55`

Configuration keys:

- `generic_localparts`
- `min_digits`
- `weight`

Important behavior:

- custom `generic_localparts` should be lowercase because the localpart is normalized to lowercase before comparison
- this filter does nothing useful unless both name and email are available
- single-token names such as `Madonna` or `Prince` do not match because the filter requires at least two name tokens

### `:message_repeats_contact_details`

Use this when you want to catch messages that stuff the same contact detail over and over or dump too many contact points into one message.

It reads from:

- `value:` when `attribute == :message`
- otherwise `context[:message]` or `record.message`

It extracts:

- email addresses
- `http` and `https` URLs
- phone-like strings

It matches when either condition is true:

- any extracted contact point is repeated at least `repeat_threshold` times
- total extracted contact points is at least `max_contact_points`

Default behavior:

- `repeat_threshold` = `2`
- `max_contact_points` = `3`
- score = `weight`
- `weight` = `0.5`

Important behavior:

- three different contact points can still match because the total-count branch is independent of repetition
- only `http` and `https` URLs are extracted

## Practical Advice

- Run `:garbage_name` against name attributes, not every attribute.
- Run `:name_email_mismatch` against either `:name` or `:email`, but only when the paired field is available.
- Keep these as supporting signals. Identity heuristics are useful, but they are not a license to hard-block every odd-looking lead.
