require 'bootstrap_upgrade'

module Twitter
  module Bootstrap
    module Rails
      # The tables live in the bootstrap-upgrade gem (bootstrap-upgrade/ in this repo).
      LegacyMarkup = ::BootstrapUpgrade::To5
    end
  end
end
