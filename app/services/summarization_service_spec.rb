require 'rails_helper'

RSpec.describe SummarizationService do
  describe '#call' do
    let(:long_text) { "This is a long text that needs to be summarized. " * 10 }
    let(:service) { described_class.new(long_text) }
    
    before do
      Rails.application.credentials.stub(:openai_api_key).and_return("test_key")
    end
    
    it 'returns a summary for long text' do
      # Mock the HTTP response
      mock_response = {
        'choices' => [
          {
            'message' => {
              'content' => 'This is a test summary.'
            }
          }
        ]
      }
      
      allow(HTTParty).to receive(:post).and_return(
        double(success?: true, parsed_response: mock_response)
      )
      
      result = service.call
      expect(result).to eq('This is a test summary.')
    end
    
    it 'returns default message for short text' do
      short_service = described_class.new("Short")
      result = short_service.call
      expect(result).to eq("Text too short for summarization.")
    end
  end
end
