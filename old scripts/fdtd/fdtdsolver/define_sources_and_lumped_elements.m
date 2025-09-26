disp('defining sources and lumped element components');
voltage_sources = [];
current_sources = [];
diodes = [];
resistors = [];
inductors = [];
capacitors = [];

% define source waveform types and parameters
waveforms.sinusoidal(1).frequency = 1e9;
waveforms.sinusoidal(2).frequency = 5e8;
waveforms.unitstep(1).start_timestep = 50;

voltagesources(1).min_x = 4e-3;
voltagesources(1).min_y = 0;
voltagesources(1).min_z = 0;
voltagesources(1).max_x = 5.8e-3;
voltagesources(1).max_y = 0.4e-3;
voltagesources(1).max_z = 1e-3;
voltagesources(1).direction = 'zp';
voltagesources(1).resistance = 50;
voltagesources(1).magnitude = 1;
voltagesources(1).waveform_type = 'gaussian';
voltagesources(1).waveform_index = 1;

resistors(1).min_x = 4.8e-3;
resistors(1).min_y = 17.6e-3;
resistors(1).min_z = 0;
resistors(1).max_x = 5.2e-3;
resistors(1).max_y = 18e-3;
resistors(1).max_z = 1e-3;
resistors(1).direction = 'z';
resistors(1).resistance = 100;
