function yagiAntenna1 = crossYagi_VHF(az_a, el_a,phi_a)
% Elements length for Antenna 1
R1   = 41.25  * 0.0254;
E1   = 39.063 * 0.0254;
D1_1 = 37.562 * 0.0254;
D1_2 = 36     * 0.0254;

% Elements length for Antenna 2
R2   = 41.25  * 0.0254;
E2   = 39.063 * 0.0254;
D2_1 = 37.562 * 0.0254;
D2_2 = 36     * 0.0254;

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
yagiAntenna1.Exciter.Spacing = 0.0061;
yagiAntenna2.Exciter.Spacing = 0.0061;
% set the lengths of the exciters (311 mm from the datasheet)
yagiAntenna1.Exciter.Length = E1;
yagiAntenna2.Exciter.Length = E2;
% set the number of directors (13 from the datasheet)
yagiAntenna1.NumDirectors = 2;
yagiAntenna2.NumDirectors = 2;
% set the director lengths (D1 - D13 from the datasheet)
yagiAntenna1.DirectorLength = [D1_1 D1_2];
yagiAntenna2.DirectorLength = [D2_1 D2_2];
% Set the director spacings
D1_2s = 11.5 * 0.0254;
D1_3s = 18   * 0.0254;

D2_2s = 11.5 * 0.0254;
D2_3s = 18   * 0.0254;


yagiAntenna1.DirectorSpacing =[D1_2s D1_3s];
yagiAntenna2.DirectorSpacing =[D2_2s D2_3s];
% yagiAntenna1.DirectorSpacing = 0.212045;
% yagiAntenna2.DirectorSpacing = 0.212045;

% set the reflector lengths (330 mm from the datasheet)

yagiAntenna1.ReflectorLength = R1;
yagiAntenna2.ReflectorLength = R2;

% set the reflector spacings (136.75 mm from the datasheet)
R1s = 6 * 0.0254;
R2s = 6 * 0.0254;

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
% yagiAntenna2.Tilt = [az_b,90-el_b,phi_b];
% % set the tilt axis of the second antenna
% yagiAntenna2.TiltAxis = [0 0 1;0 1 0;0 0 1];



% % create a conformal array to represent the composite antenna
% crossPolYagiAntenna = conformalArray;
% % fill the conformal array with the antennas
% crossPolYagiAntenna.Element = [yagiAntenna1 yagiAntenna2];
% % put the first element at the origin
% crossPolYagiAntenna.ElementPosition(1,:) = [0 0 0];
% % offset the antenna in the other plane (0.17145 m from datasheet)
% deltayagi=convlength(20.188,'in','m');
% crossPolYagiAntenna.ElementPosition(2,:) = [0 0 deltayagi];
% % apply a 90 degree phase shift between the two antennas
% crossPolYagiAntenna.PhaseShift = [0 90];

end