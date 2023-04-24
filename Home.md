# hausmaus

## Architecture

Proposed architecture

![arch](./hausmaus.png)

## Functional requirements

`hausmaus` shall be the home automation software running on the unipi neuron platform:

By domain:

- lighting: turn on / off, change brightness, fade in / out, ...
- covers: pull up / down, go to position, ...
- alarm: detect open windows, doors, detect PIR movements, ...
- temperature: read out temperature sensors

By input interface:

- push button: quick toggle (on, off), fade in, fade out, ...
- web app / phone app: typically home assistant

By protocol:

- MQTT: to interface with home assistant
- modbus: to interface between the different unipi modules
- DALI: to interface with digital light control

Hausmaus should make all relevant MQTT interfaces available through a discovery topic.

## Non-functional requirements

### Performance

Performance is critical; all inputs should be processed directly

- all inputs should be processed immeadiately without noticeable delay (< 150 ms ?)
- any output change should be visible over MQTT and should reflect the state of the output
- the unipi / raspberry platform is limited in both memory and CPU and should have a low memory footprint

### Scalability

The software would typically run on each of the unipi neuron nodes so do not need to scale beyond their own hardware.
A single instance on each node should be enough.

### Availability

- the system should be always available
- exception: updates to the software

### Failover

- The unipi modules are protected by a 24V battery failover in case of power failure
- The OS should manage restarts of the software if it's running as a daemon service
- Perhaps also make use of the hardware-controlled watchdog to restart where needed

### Security

- There should be no need to expose this system on the public internet
- There shall be an MQTT intetface (e.g. to interact with home assistant). This one should ideally also be protected with a password and optionally mTLS

### Audit

- The application should write local logs for debugging purposes
- All states are in principle exposed over MQTT -- which should end up in home assistant, which has the logging

### Fault tolerance and resilience

- Examine whether we can use a higher MQTT QoS level to ensure proper handling
- Priority should go to handling the comms via modbus, only then MQTT
- Application errors should worst-case trigger a restart of the application

### Internationalization and localization

- Nothing noteworthy here, since it's a full backend application

### Monitoring and management

- The application should run stand-alone on the different unipi nodes
- The unipi nodes themselves are reachable through SSH
- Nice-to-have: centralized, shared configuration which the different nodes pull to get updates
- Nice-to-have: an API to manage the state of the application (e.g., to trigger a config update)

### Data retention and archiving

- There should be no real persistent data; log files should be handled by systemd -- which means they are rotated (?)

### Interoperability

- MQTT is the interface for external systems
- nice-to-have: a HTTP API to get the status of the different I/O
