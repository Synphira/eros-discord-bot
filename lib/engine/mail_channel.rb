# frozen_string_literal: true

module Engine
  # Support-server channel for owner mail replies and goal-clear notes.
  # The web tower has no Discord bot, so posts stay quiet until the bot installs.
  module MailChannel
    GUILD_ID = 1_552_733_580_067_872_798
    CHANNEL_ID = 1_588_315_006_683_054_171

    @bot = nil

    module_function

    def install!(bot)
      @bot = bot
    end

    def channel
      return nil unless @bot

      found = @bot.channel(CHANNEL_ID)
      return nil unless found

      server_id = found.server&.id if found.respond_to?(:server)
      return nil if server_id && server_id.to_i != GUILD_ID

      found
    rescue StandardError => e
      warn "[mail channel] could not resolve channel #{CHANNEL_ID}: #{e.message}"
      nil
    end

    def announce_weekly!(goal, row)
      post!(weekly_text(goal, row))
    end

    def announce_season!(goal, row)
      post!(season_text(goal, row))
    end

    def announce_boost!(tier)
      post!(boost_text(tier))
    end

    def boost_text(tier)
      boosts = tier[:boosts].to_i
      reward = tier[:reward].to_i
      pretty = reward.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse
      "The support server reached **#{boosts} boosts**.\n\n" \
        "Every delver has **#{pretty} LP** waiting in `/equipment` → Mail. " \
        "Play here and the tower pays a little more. Boosters feel it too.\n\n" \
        'I counted every one. Come claim it.'
    end

    def weekly_text(goal, row)
      name = goal[:name]
      reward = row[:reward].to_i
      target = row[:target].to_i
      unit = goal[:unit]
      "The week kept its count.\n\n" \
        "**#{name}** is cleared. **#{target}** #{unit}, and the halls are done asking. " \
        "Every delver has **#{reward} LP** waiting in `/equipment` → Mail.\n\n" \
        'Come take what you earned. I already set it aside.'
    end

    def season_text(goal, row)
      name = goal[:name]
      reward = row[:reward].to_i
      bonus = row[:bonus].to_i
      treats = goal[:treats].to_i.positive? ? ', and a handful of seasonal treats' : ''
      "The season filled its meter.\n\n" \
        "**#{name}** is cleared. Every delver has **#{reward} LP** waiting in `/equipment` → Mail. " \
        "If you played, there is **#{bonus} LP** more#{treats}.\n\n" \
        'I watched the tower finish it. Good.'
    end

    def post!(text)
      return if text.to_s.empty?

      dest = channel
      unless dest
        warn "[mail channel] goal note not posted; channel #{CHANNEL_ID} is unreachable." if @bot
        return
      end

      dest.send_message(text, false, nil, nil, false)
    rescue StandardError => e
      warn "[mail channel] goal note failed: #{e.class}: #{e.message}"
    end
  end
end
