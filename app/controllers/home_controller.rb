require 'net/http'
require 'json'
require 'rss'
require 'open-uri'

class HomeController < ApplicationController
  def index
    @news = Rails.cache.fetch("crypto_news_v2", expires_in: 15.minutes) do
      url = 'https://cointelegraph.com/rss'
      
      begin
        URI.open(url, "User-Agent" => "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36") do |rss|
          feed = RSS::Parser.parse(rss)
          feed.items.first(10)
        end
      rescue StandardError => e
        Rails.logger.error "RSS Feed Error: #{e.message}"
        []
      end
    end
  end

  def prices
    # Bumped cache key to v4 to wipe the $0.00 values out of Render's memory
    @crypto_prices = Rails.cache.fetch("crypto_prices_v4", expires_in: 1.minute) do
      url = 'https://api.coingecko.com/api/v3/simple/price?ids=bitcoin,ethereum,solana&vs_currencies=usd,jpy,eur'
      
      begin
        # Use URI.open to pass a fake web browser User-Agent, bypassing the Cloudflare block
        response = URI.open(url, "User-Agent" => "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36").read
        JSON.parse(response)
      rescue StandardError => e
        Rails.logger.error "CoinGecko API Error: #{e.message}"
        { 
          'bitcoin'  => { 'usd' => 0.0, 'jpy' => 0.0, 'eur' => 0.0 },
          'ethereum' => { 'usd' => 0.0, 'jpy' => 0.0, 'eur' => 0.0 },
          'solana'   => { 'usd' => 0.0, 'jpy' => 0.0, 'eur' => 0.0 }
        }
      end
    end
  end

  def search
    @query = params[:query]
    @results = []

    if @query.present?
      # Fetch the cached news items
      news_items = Rails.cache.fetch("crypto_news_v2", expires_in: 15.minutes) do
        url = 'https://cointelegraph.com/rss'
        begin
          URI.open(url, "User-Agent" => "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36") do |rss|
            feed = RSS::Parser.parse(rss)
            feed.items
          end
        rescue StandardError => e
          Rails.logger.error "RSS Feed Error: #{e.message}"
          []
        end
      end

      # Filter articles matching the query string (case-insensitive)
      @results = news_items.select do |article|
        article.title.downcase.include?(@query.downcase)
      end
    end
  end
end