require 'rails_helper'

RSpec.describe TranscriptionsController, type: :controller do
  describe 'GET #summary' do
    let(:transcription) { create(:transcription, summary: "Test summary") }
    
    it 'returns the summary when present' do
      get :summary, params: { id: transcription.id }
      
      expect(response).to be_successful
      json_response = JSON.parse(response.body)
      expect(json_response['summary']).to eq("Test summary")
    end
  end
  
  describe 'POST #create' do
    let(:valid_params) { { transcription: { content: "Test transcription content" } } }
    
    it 'creates a new transcription' do
      expect {
        post :create, params: valid_params
      }.to change(Transcription, :count).by(1)
    end
    
    it 'returns success response' do
      post :create, params: valid_params
      
      expect(response).to be_successful
      json_response = JSON.parse(response.body)
      expect(json_response['status']).to eq('success')
    end
  end
end
