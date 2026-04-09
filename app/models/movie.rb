class Movie < ApplicationRecord
  def self.all_ratings
    %w[G PG PG-13 R]
  end

  def self.with_ratings(ratings, sort_by)
    if ratings.nil?
      all.order sort_by
    else
      where(rating: ratings.map(&:upcase)).order sort_by
    end
  end

  def self.find_in_tmdb(criteria, api_key = nil)
    criteria = criteria.symbolize_keys
    key = api_key || ENV.fetch('TMDB_API_KEY', '')
    query = {
      api_key: key,
      query: criteria[:title].to_s
    }
    query[:year] = criteria[:release_year] if criteria[:release_year].present?
    query[:language] = 'en-US' if criteria[:language].to_s == 'en'

    response = Faraday.get('https://api.themoviedb.org/3/search/movie', query)
    return [] unless response.success?

    data = JSON.parse(response.body)
    (data['results'] || []).map { |result| build_from_tmdb_result(result) }
  rescue JSON::ParserError
    []
  end

  def self.build_from_tmdb_result(result)
    rd = result['release_date'].presence
    Movie.new(
      title: result['title'].presence || result['original_title'],
      rating: 'R',
      description: result['overview'].presence || '',
      release_date: rd ? Date.parse(rd) : nil
    )
  end
  private_class_method :build_from_tmdb_result
end
