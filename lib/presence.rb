# frozen_string_literal: true

require 'json'

module Presence
  DEFAULT_INTERVAL = 120
  MIN_INTERVAL = 30
  DEBOUNCE_SECONDS = 15
  ACTIVITY_LIMIT = 128
  FRIDAY_TAG = ' — unlucky Friday the 13th in the temple'

  # Off-season lines. Discord supplies the verb: Playing, Watching, or
  # Listening to. Seasonal presence stays the count plus the season line.
  OFF_SEASON = [
    { type: :playing, text: :count },
    { type: :watching, text: 'delvers take the stairs down.' },
    { type: :listening, text: 'the temple breathe.' },
    { type: :playing, text: 'in Syn\'s parlour.' },
    { type: :watching, text: 'Berry\'s counter.' },
    { type: :listening, text: 'Covar\'s living shelves.' },
    { type: :watching, text: 'Pip set a trap.' },
    { type: :listening, text: 'Nectar\'s shrine.' },
    { type: :playing, text: 'at Nerys\'s grove counter.' },
    { type: :watching, text: 'the clergy wait below.' },
    { type: :listening, text: 'Eros on floor 35.' },
    { type: :playing, text: 'with curses that remember you.' },
    { type: :watching, text: 'living gear listen.' },
    { type: :listening, text: 'altars fill with Attention.' },
    { type: :playing, text: :weekly },
    { type: :watching, text: 'Fang sketch the next rooms.' },
    { type: :listening, text: 'Vex and the Original.' },
    { type: :watching, text: 'the First Altar stone.' }
  ].freeze

  @counts = {}
  @last_key = nil
  @slot = 0
  @pending = false
  @lock = Mutex.new

  module_function

  def members_intent?
    ENV.fetch('SERVER_MEMBERS_INTENT', '').strip.casecmp?('true')
  end

  def interval
    [ENV.fetch('PRESENCE_REFRESH_SECONDS', DEFAULT_INTERVAL).to_i, MIN_INTERVAL].max
  end

  def count_text(users, towers)
    "with #{users} #{users == 1 ? 'user' : 'users'} in #{towers} #{towers == 1 ? 'tower' : 'towers'}."
  end

  def season_active?(now = Time.now)
    defined?(Engine::Seasons) && Engine::Seasons.respond_to?(:active?) && Engine::Seasons.active?(nil, now)
  end

  def friday_13?(now = Time.now)
    defined?(Engine::Seasons) && Engine::Seasons.respond_to?(:friday_13?) && Engine::Seasons.friday_13?(now)
  end

  def weekly_mood(now = Time.now)
    return nil unless defined?(Engine::Weekly) && Engine::Weekly.respond_to?(:current)

    Engine::Weekly.current(now)&.dig(:name)
  rescue StandardError
    nil
  end

  def clip(text)
    text = text.to_s
    return text if text.length <= ACTIVITY_LIMIT

    text[0, ACTIVITY_LIMIT]
  end

  def with_friday(text, now = Time.now)
    return text unless friday_13?(now)

    "#{text.to_s.sub(/\.\z/, '')}#{FRIDAY_TAG}."
  end

  def off_season_status(users, towers, now = Time.now)
    line = OFF_SEASON[@slot % OFF_SEASON.size]
    text = case line[:text]
           when :count then count_text(users, towers)
           when :weekly
             mood = weekly_mood(now)
             mood ? "under #{mood}." : 'under this week\'s tower mood.'
           else
             line[:text]
           end
    { type: line[:type], text: clip(with_friday(text, now)) }
  end

  def status_for(users, towers, now = Time.now)
    if season_active?(now) && Engine::Seasons.respond_to?(:presence_text)
      { type: :playing, text: clip(Engine::Seasons.presence_text(users, towers, now)) }
    else
      off_season_status(users, towers, now)
    end
  end

  def text_for(users, towers)
    status_for(users, towers)[:text]
  end

  def advance!
    @lock.synchronize { @slot = (@slot + 1) % OFF_SEASON.size }
  end

  def fetch_counts!(bot)
    fresh = {}
    bot.servers.each_value do |server|
      data = JSON.parse(Discordrb::API::Server.resolve(bot.token, server.id, true))
      fresh[server.id] = data['approximate_member_count'] || server.member_count.to_i
    rescue StandardError
      fresh[server.id] = @counts[server.id] || server.member_count.to_i
    end
    @lock.synchronize { @counts = fresh }
  end

  def apply!(bot, use_cache: false)
    counts = @lock.synchronize { @counts.dup }
    servers = bot.servers
    users = servers.each_value.sum do |s|
      use_cache || !counts.key?(s.id) ? s.member_count.to_i : counts[s.id]
    end
    status = status_for(users, servers.size)
    key = "#{status[:type]}:#{status[:text]}"
    return if key == @last_key

    case status[:type]
    when :watching then bot.watching = status[:text]
    when :listening then bot.listening = status[:text]
    else bot.game = status[:text]
    end
    @last_key = key
  rescue StandardError => e
    warn "[presence] Update failed: #{e.message}"
  end

  def refresh!(bot, rotate: false)
    fetch_counts!(bot)
    apply!(bot)
    advance! if rotate && !season_active?
  end

  def schedule_cached!(bot)
    @lock.synchronize do
      return if @pending

      @pending = true
    end
    Thread.new do
      sleep DEBOUNCE_SECONDS
      @lock.synchronize { @pending = false }
      @lock.synchronize { bot.servers.each_value { |s| @counts[s.id] = s.member_count.to_i } }
      apply!(bot, use_cache: true)
    end
  end

  def install!(bot)
    bot.ready { Thread.new { refresh!(bot) } }
    bot.server_create { Thread.new { refresh!(bot) } }
    bot.server_delete { Thread.new { refresh!(bot) } }
    if members_intent?
      bot.member_join { schedule_cached!(bot) }
      bot.member_leave { schedule_cached!(bot) }
    end

    Thread.new do
      loop do
        sleep interval
        refresh!(bot, rotate: true) if bot.connected?
      rescue StandardError => e
        warn "[presence] Loop error: #{e.message}"
      end
    end
  end
end
