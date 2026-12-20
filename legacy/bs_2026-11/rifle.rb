# 突击步枪系统：10连击 / 弹量 / 换弹 / 压制敌方行动值 / 15级强化
module ConaproRifle
  WEAPON_ID = 500
  SKILL_ID  = 996
  MAX_LEVEL = 15

  def self.state(actor)
    (@state ||= {})[actor.id] ||= { ammo: ammo_max(1), level: 1, reload: 0 }
  end

  def self.level(actor)
    state(actor)[:level]
  end

  def self.ammo_max(level)
    return 60 if level >= 15
    return 50 if level >= 5
    40
  end

  def self.reload_turns(level)
    level >= 10 ? 1 : 2
  end

  # 伤害倍率：随等级大幅提升
  def self.mult(actor)
    lv = actor.respond_to?(:id) ? level(actor) : 1
    1.0 + 0.22 * (lv - 1) + (lv >= 15 ? 2.0 : 0.0)
  end

  def self.rifle_equipped?(actor)
    return false unless actor.respond_to?(:equips)
    actor.equips.any? { |w| w && w.id == WEAPON_ID }
  end

  def self.using_rifle?(actor, item)
    rifle_equipped?(actor) && item.is_a?(RPG::Skill) && item.id == SKILL_ID
  end

  # 全队有人在用突击步枪且还有子弹 → 敌人不长 AP
  def self.suppressing?
    return false unless $game_party
    $game_party.members.any? do |a|
      next false unless rifle_equipped?(a)
      s = state(a)
      s[:reload] <= 0 && s[:ammo] > 0
    end
  rescue
    false
  end

  def self.upgrade(actor)
    s = state(actor)
    return 0 if s[:level] >= MAX_LEVEL
    s[:level] += 1
    s[:ammo] = ammo_max(s[:level])
    s[:reload] = 0
    s[:level]
  end
end

# ---- 攻击拦截：弹量/换弹 ----
if defined?(Scene_Battle)
  class Scene_Battle
    unless method_defined?(:conapro_rifle_use_item)
      alias conapro_rifle_use_item use_item
    end
    def use_item
      subj = @subject
      if subj && subj.respond_to?(:current_action) && subj.current_action
        item = subj.current_action.item
        if ConaproRifle.using_rifle?(subj, item)
          st = ConaproRifle.state(subj)
          if st[:reload] > 0
            st[:reload] -= 1
            st[:ammo] = ConaproRifle.ammo_max(st[:level]) if st[:reload] <= 0
            @log_window.add_text("换弹中…", 1) rescue nil
            @subject.current_action.clear
            return
          end
          if st[:ammo] < 10
            st[:reload] = ConaproRifle.reload_turns(st[:level])
            @log_window.add_text("子弹耗尽，开始换弹", 1) rescue nil
            @subject.current_action.clear
            return
          end
          st[:ammo] -= 10
        end
      end
      conapro_rifle_use_item
    end
  end
end

# ---- 敌方 AP 压制 ----
if defined?(Game_Battler)
  class Game_Battler
    unless method_defined?(:conapro_rifle_ap_gain)
      alias conapro_rifle_ap_gain ap_gain_point
    end
    def ap_gain_point
      if respond_to?(:opponent?) && opponent? && ConaproRifle.suppressing?
        return 0
      end
      conapro_rifle_ap_gain
    end
  end
end

# ---- 15级必中 ----
if defined?(Game_Battler)
  class Game_Battler
    unless method_defined?(:conapro_rifle_item_eva)
      alias conapro_rifle_item_eva item_eva
    end
    def item_eva(user, item)
      if item.is_a?(RPG::Skill) && item.id == ConaproRifle::SKILL_ID &&
         user.respond_to?(:id) && ConaproRifle.level(user) >= 15
        return 0.0
      end
      conapro_rifle_item_eva(user, item)
    end
  end
end
