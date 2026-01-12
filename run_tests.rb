#!/usr/bin/env ruby
# Simple test runner for all test files

require 'minitest/autorun'

# Load all test files
Dir['tests/*_test.rb'].each do |test_file|
  require_relative test_file
end
