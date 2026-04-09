require 'rails_helper'

describe Movie do
  describe 'searching TMDB by keyword' do
    it 'calls Faraday.get when searching TMDb' do
      stub_response = double('faraday_response', success?: true, body: '{"results":[]}')
      expect(Faraday).to receive(:get).and_return(stub_response)
      Movie.find_in_tmdb({ title: 'hacker', language: 'en' })
    end

    it 'calls TMDb with valid API key' do
      results = Movie.find_in_tmdb({ title: 'hacker', language: 'en' })
      expect(results.length).to eq(2)
    end
  end
end
