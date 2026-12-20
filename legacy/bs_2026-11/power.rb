
module ConaproPower
  HERO_ID     = 2
  SCALE_LEVEL = 500.0
  MAX_MULT    = 200.0

  
  def self.mult(level)
    lv = level.to_f
    return 1.0 if lv <= 1
    t = (lv - 1.0) / (SCALE_LEVEL - 1.0)
    1.0 + (MAX_MULT - 1.0) * (t * t)
  end

  
  def self.reduce(level)
    1.0 + (mult(level) - 1.0) * 0.6
  end

  
  def self.exp_factor(level)
    mult(level)
  end
end

if defined?(Game_Battler)
  class Game_Battler
    unless method_defined?(:conapro_power_mdv)
      alias conapro_power_mdv make_damage_value
    end
    def make_damage_value(user, item)
      conapro_power_mdv(user, item)
      return unless @result && user.respond_to?(:level)
      if user.is_a?(Game_Actor) && user.id == ConaproPower::HERO_ID
        f = ConaproPower.mult(user.level)
        @result.hp_damage = (@result.hp_damage * f).to_i if @result.hp_damage > 0
      elsif is_a?(Game_Actor) && id == ConaproPower::HERO_ID
        f = ConaproPower.reduce(level)
        @result.hp_damage = (@result.hp_damage / f).to_i if @result.hp_damage > 0
      end
    rescue
    end
  end
end
