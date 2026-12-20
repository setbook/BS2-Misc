
module ConaproUnlock
  def self.learn_all(actor)
    cid = actor.instance_variable_get(:@class_id)
    data = $data_classes && $data_classes[cid]
    return unless data
    (data.learnings || []).each { |l| actor.learn_skill(l.skill_id) }
  rescue
  end

  def self.apply_all
    $game_party.members.each { |a| learn_all(a) } if $game_party
  rescue
  end
end

if defined?(Game_Actor)
  class Game_Actor
    unless method_defined?(:conapro_unlock_init_skills)
      alias conapro_unlock_init_skills init_skills
    end
    def init_skills
      conapro_unlock_init_skills   
      ConaproUnlock.learn_all(self) 
    end
  end
end

if defined?(Scene_Map)
  class Scene_Map
    unless method_defined?(:conapro_unlock_start)
      alias conapro_unlock_start start
    end
    def start
      ConaproUnlock.apply_all
      conapro_unlock_start
    end
  end
end
