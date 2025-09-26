function yagiAntenna1 = crossYagi_UHF(az_a, el_a,phi_a)

% Elements length for Antenna 1
R1   = 13.687 * 0.0254;   % Reflector dipole
E1   = 13.625 * 0.0254;   % Exciter dipole
D1_1 = 12.625 * 0.0254;   % Director dipole 1
D1_2 = 12.250 * 0.0254;   % Director dipole 2
D1_3 = 11.937 * 0.0254;   % Director dipole 3
D1_4 = 11.750 * 0.0254;   % Director dipole 4
D1_5 = 11.531 * 0.0254;   % Director dipole 5
D1_6 = 11.375 * 0.0254;   % Director dipole 6

% Elements length for Antenna 2
R2   = 13.687 * 0.0254;
E2   = 13.625 * 0.0254;
D2_1 = 12.625 * 0.0254;
D2_2 = 12.250 * 0.0254;
D2_3 = 11.937 * 0.0254;
D2_4 = 11.750 * 0.0254;
D2_5 = 11.531 * 0.0254;
D2_6 = 11.375 * 0.0254;

% create a yagiUda object called "yagiAntenna1"
yagiAntenna1 = yagiUda;
% create a yagiUda object called "yagiAntenna2"
yagiAntenna2 = yagiUda;
% set the exciters of the antennas to a dipoleFolded object
yagiAntenna1.Exciter = dipoleFolded;
yagiAntenna2.Exciter = dipoleFolded;
% set the width of the exciters
yagiAntenna1.Exciter.Width = 0.0120;
yagiAntenna2.Exciter.Width = 0.0120;

% set the spacings of the exciters
yagiAntenna1.Exciter.Spacing = 0.0061; %Spacing Exciter
yagiAntenna2.Exciter.Spacing = 0.0061;
% set the lengths of the exciters (311 mm from the datasheet)
yagiAntenna1.Exciter.Length = E1;
yagiAntenna2.Exciter.Length = E2;
% set the number of directors (13 from the datasheet)
yagiAntenna1.NumDirectors = 6;
yagiAntenna2.NumDirectors = 6;
% set the director lengths (D1 - D13 from the datasheet)
yagiAntenna1.DirectorLength = [D1_1 D1_2 D1_3 D1_4 D1_5 D1_6];
yagiAntenna2.DirectorLength = [D2_1 D2_2 D2_3 D2_4 D2_5 D2_6];
% set the director spacings 

% Spacing for Antenna 1 Directors
D1_2s = 2.438  * 0.0254;
D1_3s = 6.313  * 0.0254;
D1_4s = 8.562  * 0.0254;
D1_5s = 9.938  * 0.0254;
D1_6s = 9.75   * 0.0254;
D1_7s = 9.437  * 0.0254;

% Spacing for Antenna 2 Directors
D2_2s = 2.438  * 0.0254;  % Spacing director 1
D2_3s = 6.313  * 0.0254;  % Spacing director 2
D2_4s = 8.562  * 0.0254;  % Spacing director 3
D2_5s = 9.938  * 0.0254;  % Spacing director 4
D2_6s = 9.75   * 0.0254;  % Spacing director 5
D2_7s = 9.437  * 0.0254;  % Spacing director 6



yagiAntenna1.DirectorSpacing =[D1_2s D1_3s D1_4s D1_5s D1_6s D1_7s];
yagiAntenna2.DirectorSpacing =[D2_2s D2_3s D2_4s D2_5s D2_6s D2_7s];
% yagiAntenna1.DirectorSpacing = 0.212045;
% yagiAntenna2.DirectorSpacing = 0.212045;

% set the reflector lengths (330 mm from the datasheet)

yagiAntenna1.ReflectorLength = R1;
yagiAntenna2.ReflectorLength = R2;

% set the reflector spacings (136.75 mm from the datasheet)
% Spacing for Reflectors
R1s = 2.562 * 0.0254;  % Spacing reflector 1
R2s = 2.562 * 0.0254;

yagiAntenna1.ReflectorSpacing = R1s;
yagiAntenna2.ReflectorSpacing = R2s;
% yagiAntenna1.ReflectorSpacing = 0.13675;
% yagiAntenna2.ReflectorSpacing = 0.13675;

%%Tilt section
% set the tilt of the first antenna. Set at 45 degrees
 yagiAntenna1.Tilt = [az_a,90-el_a,phi_a];
% set the tilt axis of the first antenna
yagiAntenna1.TiltAxis = [0 0 1;0 1 0;0 0 1];
% % set the tilt of the second antenna % Set at -45 degrees
% % yagiAntenna2.Tilt = [az_b,90-el_b,phi_b];
% % set the tilt axis of the second antenna
% % yagiAntenna2.TiltAxis = [0 0 1;0 1 0;0 0 1];


% % create a conformal array to represent the composite antenna
% crossPolYagiAntenna = conformalArray;
% % fill the conformal array with the antennas
% crossPolYagiAntenna.Element = [yagiAntenna1 yagiAntenna2];
% % put the first element at the origin
% crossPolYagiAntenna.ElementPosition(1,:) = [0 0 0];
% % offset the antenna in the other plane (0.17145 m from datasheet)
% deltayagi=convlength(6.75,'in','m');
% crossPolYagiAntenna.ElementPosition(2,:) = [0 0 deltayagi];
% % apply a 90 degree phase shift between the two antennas
% crossPolYagiAntenna.PhaseShift = [0 90];

end