# System context

- Product: Flight Control Hardware (FCH), electronic boards for autonomous flight control of a remotely piloted aircraft system (RPAS).
- Organization: Trail Aerospace.
- Key stakeholders: Systems Engineering, Hardware Design, Verification, Safety/Certification.
- Quality attributes: Safety, Reliability, Verifiability, Traceability.
- Constraints: Regulatory (Canadian Aviation Regulations, CAR Standard 922 for the declared operations), power, thermal, environmental envelope.

## High-level components
Defined by the high-level functions in `docs/functions/high_level_functions.yaml`:
- Stability & control
- Navigation solution
- Power distribution
- Operational awareness
- Mission management
- Payload management
- Health and status reporting
- Health monitoring
- Emergency & failsafe management
- Remote control
- Aircraft information broadcasting
- Collision avoidance

## Regulatory context
Certification L0 requirements (`docs/requirements/L0/L0-FCH-SYSTEM.yaml`) derive from CAR Standard 922 for operations 901.87(a) small and medium, 901.69(g) and 901.69(h). See `docs/reference_information/car_901_and_standard_922.md`.
