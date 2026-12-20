# 上限解放 v4：仅主角享受全部强化，其他队员保持原版
module ConaproCaps
  HERO_ID   = 2

  MAX_GOLD  = 1_000_000_000_000
  MAX_ITEMS = 99_999
  MAX_LEVEL = 99_999

  # 主角：原版 ×100
  HERO_HP  = 9_999_999_900
  HERO_MP  = 999_999_900
  HERO_OTH = 9_999_900

  # 其他人：保持原版
  N_HP  = 999_999
  N_MP  = 9_999
  N_OTH = 999

  def self.hero?(battler)
    battler.is_a?(Game_Actor) && battler.id == HERO_ID
  rescue
    false
  end

  def self.apply
    Game_Party.class_eval do
      def max_gold; ConaproCaps::MAX_GOLD; end
      def max_item_number(_item); ConaproCaps::MAX_ITEMS; end
    end

    Game_Actor.class_eval do
      unless method_defined?(:conapro_orig_max_level)
        alias_method :conapro_orig_max_level, :max_level
      end
      def max_level
        id == ConaproCaps::HERO_ID ? ConaproCaps::MAX_LEVEL : conapro_orig_max_level
      end
    end

    Game_BattlerBase.class_eval do
      def param_max(param_id)
        if ConaproCaps.hero?(self)
          case param_id
          when 0 then ConaproCaps::HERO_HP
          when 1 then ConaproCaps::HERO_MP
          else ConaproCaps::HERO_OTH
          end
        else
          case param_id
          when 0 then ConaproCaps::N_HP
          when 1 then ConaproCaps::N_MP
          else ConaproCaps::N_OTH
          end
        end
      end
    end

    Game_Actor.class_eval do
      unless method_defined?(:conapro_orig_exp_for_level)
        alias_method :conapro_orig_exp_for_level, :exp_for_level
      end
      def exp_for_level(level)
        base = conapro_orig_exp_for_level(level)
        return base if level <= 1
        return base unless id == ConaproCaps::HERO_ID
        if defined?(ConaproPower)
          (base * ConaproPower.exp_factor(level)).to_i
        else
          base
        end
      end
    end
  rescue => e
    begin
      File.open("cheat_items.log", "a") { |f| f.puts "[#{Time.now}] caps: #{e.message}" }
    rescue
    end
  end
end
ConaproCaps.apply

if defined?(Scene_Map)
  class Scene_Map
    unless method_defined?(:conapro_caps_start)
      alias conapro_caps_start start
    end
    def start
      ConaproCaps.apply
      conapro_caps_start
    end
  end
end
