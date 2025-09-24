FactoryBot.define do
  factory :transcription do
    content { "This is a sample transcription content for testing purposes." }
    status { :processing }
    session_id { "test_session_123" }
  end
end