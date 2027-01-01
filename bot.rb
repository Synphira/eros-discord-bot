# frozen_string_literal: true

require 'bundler/setup'
require 'dotenv/load'
require 'discordrb'
require 'fileutils'

require_relative 'lib/error_reporter'
require_relative 'lib/presence'
require_relative 'lib/guild_watch'
require_relative 'config/database'
require_relative 'lib/engine/tower'
require_relative 'lib/engine/hard_mode'
require_relative 'lib/engine/seasons'
require_relative 'lib/engine/weekly'
require_relative 'lib/engine/weekly_goal'
require_relative 'lib/engine/season_goal'
require_relative 'lib/engine/mail'
require_relative 'lib/engine/mail_channel'
require_relative 'lib/engine/tower_life'
require_relative 'lib/engine/halloween'
require_relative 'lib/engine/labor_day'
require_relative 'lib/engine/thanksgiving'
require_relative 'lib/engine/christmas'
require_relative 'lib/engine/new_year'
require_relative 'lib/engine/valentines'
require_relative 'lib/engine/mardi_gras'
require_relative 'lib/engine/easter'
require_relative 'lib/engine/april_fools'
require_relative 'lib/engine/may_day'
require_relative 'lib/engine/midsummer'
require_relative 'lib/engine/pride'
require_relative 'lib/engine/elites'
require_relative 'lib/engine/title_system'
require_relative 'lib/engine/transformation_system'
require_relative 'lib/engine/hybrid_scenes'
require_relative 'lib/engine/chastity_system'
require_relative 'lib/engine/corruption'
require_relative 'lib/engine/marks'
require_relative 'lib/engine/quests'
require_relative 'lib/engine/saint_quest'
require_relative 'lib/engine/talk_portraits'
require_relative 'lib/engine/conversations'
require_relative 'lib/engine/lore_life'
require_relative 'lib/engine/residents'
require_relative 'lib/engine/alraune'
require_relative 'lib/engine/wardrobe'
require_relative 'lib/engine/codex'
require_relative 'lib/engine/regard'
require_relative 'lib/engine/biomes'
require_relative 'lib/engine/altars'
require_relative 'lib/engine/admirers'
require_relative 'lib/engine/burdens'
require_relative 'lib/engine/support_bonuses'
require_relative 'lib/engine/profile_system'
require_relative 'lib/engine/threat_calculator'
require_relative 'lib/engine/monster_types'
require_relative 'lib/engine/monster_scenes'
require_relative 'lib/engine/curse_catalog'
require_relative 'lib/engine/roaming_bosses'
require_relative 'lib/engine/aurelle'
require_relative 'lib/engine/minibosses'
require_relative 'lib/engine/sin_quest'
require_relative 'lib/engine/exploration'
require_relative 'lib/engine/combat_engine'
require_relative 'lib/engine/item_rarity'
require_relative 'lib/engine/legendaries'
require_relative 'lib/engine/shop'
require_relative 'lib/engine/treasure'
require_relative 'lib/engine/fetish_events'
require_relative 'lib/engine/random_events'
require_relative 'lib/engine/npc_system'
require_relative 'lib/engine/trainers'
require_relative 'lib/engine/content_options'
require_relative 'lib/engine/extra_events'
require_relative 'lib/engine/dev'
require_relative 'lib/engine/badges'
require_relative 'lib/character_archetypes'
require_relative 'lib/eros_ui'
require_relative 'lib/eros_helpers'

TOKEN = ENV.fetch('DISCORD_TOKEN') do
  warn 'Missing DISCORD_TOKEN. Copy .env.example → .env and set your bot token.'
  exit 1
end

CLIENT_ID = ENV['DISCORD_CLIENT_ID']

intents = %i[servers server_messages direct_messages]
intents << :server_members if Presence.members_intent?

bot = Discordrb::Commands::CommandBot.new(
  token: TOKEN,
  client_id: CLIENT_ID,
  prefix: ENV.fetch('BOT_PREFIX', 'e,').then { |p| [p, p.upcase].uniq },
  intents: intents
)
ErrorReporter.attach(bot)

# Inside a server, prefix commands are only heard in NSFW channels;
# anywhere else they are ignored in silence. Direct messages always
# reach the tower. (Slash commands and components gate themselves
# through ErosHelpers.guard_channel!, which can answer privately.)
module ErosPrefixGate
  def execute_command(name, event, arguments, chained = false, check_permissions = true)
    # Mail is answered in the log channel, so the owner can send it
    # outside an NSFW channel. The command message is deleted either way.
    ErosHelpers.note_support_play!(event)
    mail = Commands::Dev.mail_command?(name, arguments, event)
    if ErosHelpers.channel_blocked?(event) && !mail
      ErosHelpers.log_blocked!(event, "prefix command #{name}")
      return nil
    end

    super
  end
end
Discordrb::Commands::CommandBot.prepend(ErosPrefixGate)

Dir[File.expand_path('commands/**/*.rb', __dir__)].sort.each { |path| require path }

[
  Commands::Help,
  Commands::Create,
  Commands::Status,
  Commands::Explore,
  Commands::Combat,
  Commands::LevelUp,
  Commands::Curses,
  Commands::RemoveCurse,
  Commands::Shop,
  Commands::Equipment,
  Commands::Restart,
  Commands::Profile,
  Commands::Transformation,
  Commands::Rest,
  Commands::Parlour,
  Commands::Quests,
  Commands::Conversations,
  Commands::Residents,
  Commands::Codex,
  Commands::Options,
  Commands::CursedShop,
  Commands::Dev,
  Commands::Climb,
  Commands::LoreLife,
  Commands::Buttons::CreateCharacter,
  Commands::Buttons::ExplorePath,
  Commands::Buttons::Fight,
  Commands::Buttons::Flee,
  Commands::Buttons::Submit,
  Commands::Buttons::Potion,
  Commands::Buttons::LevelUp,
  Commands::Buttons::Curses,
  Commands::Buttons::RandomEvent,
  Commands::Buttons::Shop
].each { |mod| bot.include!(mod) }

bot.ready do |_event|
  begin
    Engine::CurseCatalog.sync_to_db!
    puts "Curse catalog synced (#{Curse.count} curses)."
    
    Engine::Shop.sync_to_db!
    Engine::Treasure.sync_to_db!
    Engine::Legendaries.sync_to_db!
    Engine::Alraune.sync_to_db!
    Engine::BossFights.sync_trophies!
    Engine::Wardrobe.sync_dev_gear!
    puts "Shop / treasure inventory synced (#{Equipment.count} items)."
  rescue StandardError => e
    warn "Curse catalog sync warning: #{e.message}"
    warn "Shop inventory sync warning: #{e.message}"
  end

  puts "Endless Ruins of Sin online as #{bot.profile&.username}"
  puts 'Slash commands are not re-registered on boot — run: bundle exec rake commands:register'
end

Presence.install!(bot)
GuildWatch.install!(bot)
Engine::SupportBonuses.install!(bot)
Engine::MailChannel.install!(bot)

puts 'Starting Endless Ruins of Sin Discord bot...'
bot.run
