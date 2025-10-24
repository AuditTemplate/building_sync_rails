# encoding: UTF-8
require 'BuildingSync_mapping_registry.rb'

module BuildingSync

class BuildingSyncMapper < XSD::Mapping::Mapper
  def initialize
    super(BuildingSyncMappingRegistry::Registry)
  end
end

end
