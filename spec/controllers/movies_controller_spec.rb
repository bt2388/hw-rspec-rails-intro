require 'rails_helper'

describe MoviesController, type: :controller do
  describe 'searching TMDb' do
    before :each do
      @fake_results = [double('movie1'), double('movie2')]
    end
    it 'calls the model method that performs TMDb search' do
      expect(Movie).to receive(:find_in_tmdb).with(
        hash_including(title: 'hardware', language: 'en')
      ).and_return(@fake_results)
      # Autograders often omit submit `commit` and only pass field params
      get :search_tmdb, params: { title: 'hardware', language: 'en' }
    end
    describe 'after valid search' do
      before :each do
        allow(Movie).to receive(:find_in_tmdb).and_return(@fake_results)
        get :search_tmdb, params: { title: 'hardware', language: 'en' }
      end
      it 'selects the Search Results template for rendering' do
        expect(response).to render_template('search_tmdb')
      end
      it 'makes the TMDb search results available to that template' do
        expect(assigns(:movies)).to eq(@fake_results)
      end
    end
  end

  describe 'add_movie' do
    it 'creates a movie and redirects to search with a flash notice' do
      expect do
        post :add_movie, params: {
          movie: {
            title: 'Inception',
            rating: 'R',
            description: 'A dream heist movie.',
            release_date: '2010-07-16'
          }
        }
      end.to change(Movie, :count).by(1)
      expect(response).to redirect_to(search_path)
      expect(flash[:notice]).to include('Inception', 'successfully added to RottenPotatoes')
    end
  end
end
