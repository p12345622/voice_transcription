require 'rails_helper'

RSpec.describe Transcription, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:content) }
  end
  
  describe 'enums' do
    it { should define_enum_for(:status).with_values(processing: 0, completed: 1, failed: 2) }
  end
  
  describe '#generate_summary!' do
    let(:transcription) { create(:transcription, content: "This is a test transcription with enough content to generate a summary.") }
    
    before do
      allow(SummarizationService).to receive_message_chain(:new, :call).and_return("Test summary")
    end
    
    it 'generates and saves a summary' do
      transcription.generate_summary!
      
      expect(transcription.reload.summary).to eq("Test summary")
      expect(transcription.status).to eq("completed")
    end
    
    it 'handles errors gracefully' do
      allow(SummarizationService).to receive_message_chain(:new, :call).and_raise(StandardError.new("API Error"))
      
      transcription.generate_summary!
      
      expect(transcription.reload.status).to eq("failed")
    end
  end
end
