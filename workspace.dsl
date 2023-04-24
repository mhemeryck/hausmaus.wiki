workspace "hausmaus" "hausmaus" {

  model {
    inhabitant = person "Inhabitant" "Person living inside of the house"
    hass = softwareSystem "Home Assistant" "Home Assistant" {}
    sysFs = softwareSystem "SysFs" "Unipi neuron file system IO interface wrapper"
    hausmaus = softwareSystem "hausmaus" "Home automation system" {
       readFileEvents = container "Read file Events" "Watches for file events and translates to IO events" {}
       writeFileEvents = container "Write file events" "Update IO state by writing to fs interface"
       inputModbusEvents = container "Input modbus events" "Watch for changes on the incoming events"
       outputModbusEvents = container "Output modbus events" "Watch for triggers and sends out message to other module via modbus"
       inputMQTTEvents = container "Input mqtt events" "Watch for changes on the incoming events"
       outputMQTTEvents = container "Output mqtt events" "Watch for triggers and sends out message to other module via mqtt"
       automationEngine = container "Automation Engine" "Matches input events to output events"
    }

    sysFs -> readFileEvents "Monitor file system for changes to IO"

    readFileEvents -> automationEngine "Notify about IO event from file interface"
    inputModbusEvents -> automationEngine "Notify about IO event from other module over modbus"
    inputMQTTEvents -> automationEngine "Notify about IO event from external MQTT interface"

    automationEngine -> writeFileEvents "Trigger event to update IO state on device itself"
    automationEngine -> outputModbusEvents "Trigger event to update on remote device"
    automationEngine -> outputMQTTEvents "Trigger event to update state and / or action on home assistant"

    outputMQTTEvents -> hass "Update state and / or action on home assistant"

    inhabitant -> hass "Check state of all entities"
    inhabitant -> hass "Trigger outputs"
  }

  views {
    systemlandscape "all" {
      include *
      autoLayout
    }

    container hausmaus "hausmaus" {
      include *
      autoLayout
    }

    theme default
  }
}
