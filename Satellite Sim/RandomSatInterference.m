% Interference from Satellite Constellation on Communications Link
% This example shows how to analyze interference on a downlink from a constellation 
% of satellites in a medium-Earth orbit (MEO) to a ground station located in the Pacific Ocean. 
% The interfering constellation consists of 40 satellites in a low-Earth orbit (LEO). 
% This example determines the times at which the downlink is closed, the carrier to noise plus 
% interference ratio, and the link margin.
% 
% This example requires Satellite Communications Toolbox. If you have also have Antenna Toolbox™,
% you can use this example to learn how to import antennas from Antenna Toolbox into 
% satellite scenario. If you also have Phased Array System Toolbox™, you can use this example 
% to learn how to import antennas from Phased Array System Toolbox into satellite scenario and 
% use beamforming to improve the carrier-to-noise-and-interference ratio (CNIR).
clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'


% Electronic and Mechanical Steering Angles
Az_Elec = 0; % Electronic Azimuthal Steering
El_Elec = 90; % Electronic Elevation Steering
Az_Mech = 0; % Mechanical Azimuthal Steering
El_Mech = 90; % Mechanical Elevation Steering

% Angular Grids
theta = linspace(-90, 90, 361); % Elevation angles
phi = linspace(-180, 180, 361); % Azimuth angles

%Resolution of Az/El domain
dAz=1;
dEl=0.5;
Az=-180:dAz:180;
El=-90:dEl:90;

% Frequency and Wavelength
fcUHF = 435e6;
c = physconst('LightSpeed');
lambda = c / fcUHF;
k_U = 2 * pi / lambda;


        

% Create Satellite Scenario
% Create a satellite scenario. Define the start time and stop time of the scenario. 
% Set the sample time to 60 seconds.
startTime = datetime(2021,3,17,22,52,0);               % 17 March 2021 10:52 PM UTC
stopTime = startTime + minutes(10);                    % 17 March 2021 11:02 PM UTC
sampleTime = 60;                                       % In s
sc = satelliteScenario(startTime,stopTime,sampleTime);
% Add Medium-Earth Orbit Satellite
% Add a satellite in an MEO by specifying its Keplerian orbital elements.
% This satellite is the satellite from which data is downlinked.
semiMajorAxis = 12000000;                    % In m
eccentricity = 0;
inclination = 8;                             % In degrees
raan = 0;                                    % Right ascension of ascending node, in degrees
argOfPeriapsis = 0;                          % In degrees
trueAnomaly = 343.9391;                      % In degrees
meoSat = satellite(sc, semiMajorAxis, ...
    eccentricity, ...
    inclination, ...
    raan, ...
    argOfPeriapsis, ...
    trueAnomaly, ...
    Name = "MEO Satellite", ...
    OrbitPropagator = "two-body-keplerian");
% Add Interfering Satellite Constellation
% Add the interfering satellite constellation from a two-line-element (TLE) file. 
% These satellites are placed in LEO.
interferingSat = satellite(sc,"leoSatelliteConstellation.tle");
% Add Transmitter to MEO Satellite
% Add a transmitter to the MEO satellite. This transmitter is used for the downlink. 
% Define the antenna specifications and set the operating carrier frequency to 3 GHz.
txMEOFreq = fcUHF;                   % In Hz
txMEOSat = transmitter(meoSat, ...
    Frequency = txMEOFreq, ...     % In Hz
    Power = 11);                   % In dBW
gaussianAntenna(txMEOSat, ...
    DishDiameter = 1);             % In m
% Add Transmitter to LEO Satellites
% Add a transmitter to each satellite in the LEO constellation, and then define the antenna 
% specifications. These transmitters are the ones that interfere with the downlink from the 
% MEO satellite. Set the operating carrier frequency of the interfering satellites to 2.99 GHz. 
% The example assigns each interfering satellite a random power in the range from 10 to 20 dBW.
interferenceFreq = 0.99*fcUHF;                              % In Hz
rng("default");
txInterferingSat = transmitter(interferingSat, ...
    Frequency = interferenceFreq, ...                   % In Hz
    Power = 10+10*rand(1,numel(interferingSat)));       % In dBW
gaussianAntenna(txInterferingSat, ...
    DishDiameter = 0.2);                                % In m
% Add Ground Station
% Add a ground station to the satellite scenario by specifying its latitude and longitude.
gs = groundStation(sc, ...
    0, ...                    % Latitude in degrees
    180, ...                  % Longitude in degrees
    Name = "Ground station");

groundStationAntennaType = "Random Rectangular Array";
% Add Receiver to Ground Station
% Add a receiver to the ground station. If you selected Gaussian Antenna or Parabolic Reflector, 
% attach the receiver to a gimbal, which is in turn attached to the ground station. 
% Configure the gimbal to track the MEO satellite, so that the antenna also tracks the MEO satellite.
% If you selected Uniform Rectangular Array, attach the receiver directly to the ground station. 
% Specify the mounting location and mounting angles of the gimbal and receiver, and the antenna 
% specifications appropriately.
switch groundStationAntennaType
    case "Parabolic Reflector"
        % When Gaussian Antenna or Parabolic Reflector is selected, attach
        % a gimbal to the ground station.
        gim = gimbal(gs, ...
            MountingLocation = [0;0;-5], ... % In m
            MountingAngles = [0;180;0]);     % In degrees

        % Set the gimbal to track the MEO satellite.
        pointAt(gim,meoSat);

        % When Parabolic Reflector is selected

        % Size the antenna based on the frequency
        % Requires Antenna Toolbox(TM)
        ant = design(reflectorParabolic,txMEOFreq);

        % Create the receiver object and add it to the gimbal
        rxGs = receiver(gim, ...
            Antenna = ant, ...
            MountingLocation = [0;0;1]); % In m
      
    case "Random Rectangular Array"
        
        %Random Array
        minDist=3;
        N20=20;
        r20=15;
        [x20,y20]=GPR(N20,r20,minDist);  
        z20=zeros(1,length(x20));
        
        %Matlab tools script version of Beam Pattern Analysis of Side Lobe Magnitude across all azimuth
        %angles
        stang=[Az_Elec;El_Elec];
        E1=[x20;y20;z20];
        yagi1UHF=crossYagi_UHF(0,90,0);
        ant = phased.ConformalArray(...
            'Element',yagi1UHF,...
            'ElementPosition',E1,...
            'ElementNormal',[0;0]);
        steervec1 = phased.SteeringVector("SensorArray",ant,...
            'PropagationSpeed',c);
        svUHF = steervec1(fcUHF,stang)';
        ant.Taper=svUHF;
        % matVuhf=pattern(arrayUHF,fcUHF,Az,El,'PropagationSpeed',c,...
             % 'Type','directivity');

        
        % Create the receiver object and add it to the ground station
        rxGs = receiver(gs, ...
            Antenna = ant, ...
            MountingAngles = [0;180;0]); % In degrees
end
% Create Access Analysis Between Interfering Satellite Constellation and Ground Station
% Add an access analysis between each satellite in the interfering constellation and the ground 
% station. This analysis enables the visualization of interference in the satellite scenario 
% viewer that will be launched later. Any time a satellite in the constellation is visible to 
% the ground station, there is some level of interference from that visible satellite.
ac = access(interferingSat,gs);
ac.LineColor = [1 1 0];              % Yellow
% Set Tracking Targets for Satellites
% Set the satellites to track the ground station. This ensures that the transmitter antennas on
% board each satellite track the ground station. Setting the interfering satellite transmitters 
% to track the ground station results in the worst-case interference on the downlink.
pointAt([meoSat interferingSat],gs);
% Calculate Weights of Uniform Rectangular Array
% If you selected Uniform Rectangular Array as the ground station antenna, compute the weights 
% that are required to point the main lobe towards the MEO satellite, and the nulls towards the 
% interfering satellites, thereby cancelling the interference. Assign the computed weights using 
% pointAt.
if groundStationAntennaType == "Random Rectangular Array"
    % Find the LEO satellites that are in the line of sight of the ground
    % station. These satellites are the potential interferers.
    currentInterferingSat = interferingSat(accessStatus(ac,sc.StartTime) == true);
    
    % Calculate the direction of the MEO satellite with respect to the
    % array. This is the lookout direction.
    [azd,eld] = aer(rxGs,meoSat,sc.StartTime,CoordinateFrame='body');

    % Calculate the directions of the potentially interfering satellites
    % with respect to the array. These are the null directions.
    [azn,eln] = aer(rxGs,currentInterferingSat,sc.StartTime,CoordinateFrame='body');

    % Calculate the steering vectors for the lookout direction.
    % Requires Phased Array System Toolbox.
    wd = steervec(getElementPosition(ant)/lambda,[wrapTo180(azd);-eld]);

    % Calculate the steering vector for null directions.
    % Requires Phased Array System Toolbox.
    wn = steervec(getElementPosition(ant)/lambda,[wrapTo180(azn)';-eln']);

    % Compute the response of the desired steering at null directions.
    rn = (wn'*wn)\(wn'*wd);

    % Sidelobe canceler - remove the response at null directions.
    w = wd-wn*rn;
    w1=ones(1,length(w))';

    % Assign the weights to the phased array.
    pointAt(rxGs,Weights=w);
end
% Create Desired Downlink
% Create a downlink from the transmitter on board the MEO satellite to the receiver on board 
% the ground station. This link is the downlink which encounters interference from the LEO 
% constellation.
downlink = link(txMEOSat,rxGs);

% Create Interfering Links
% Create a link between the transmitter on board each satellite in the LEO constellation and 
% the receiver on board the ground station. These links are the interferer links with the desired 
% downlink.
lnkInterference = link(txInterferingSat,rxGs);

% Launch Satellite Scenario Viewer
% Launch the Satellite Scenario Viewer with ShowDetails set to false. When the ShowDetails property 
% is set to false, only the satellites, the ground station, accesses, and links will be shown. 
% The labels and orbits will be hidden. Mouse over the satellites and the ground stations to show 
% their labels. Click on the MEO satellite so that its orbit projected up to the scenario StopTime 
% and its label are visible without mousing over. Click on the ground station so that its label is 
% visible without mousing over. The presence of the green line between the transmitter on board the 
% MEO satellite and the receiver on board the ground station signifies that the downlink can be 
% closed successfully assuming no interference from the satellite constellation exists. 
% The presence of yellow lines between a given satellite in the constellation and the ground 
% station signifies that they have access to one another, and as a result, interference from that 
% satellite exists.
v = satelliteScenarioViewer(sc,ShowDetails=false);

% Visualize Radiation Pattern of Antennas Involved in Downlink
% Visualize the radiation pattern of the transmitter antenna on board the MEO satellite and the 
% receiver on board the ground station.
pattern(txMEOSat, ...
    Size = 1000000);        % In m
pattern(rxGs,txMEOFreq, ...
    Size = 1000000);        % In m

% Set camera position and orientation to view the ground station antenna
% radiation pattern.
campos(v,-8,172,2500000);
camheading(v,40);
campitch(v,-60);


% if groundStationAntennaType == "Gaussian Antenna" || groundStationAntennaType == "Parabolic Reflector"
%     play(sc);
%     campos(v,-8,172,2500000);
%     camheading(v,40);
%     campitch(v,-60);
% end


if groundStationAntennaType == "Random Rectangular Array"
    % Set AutoSimulate to false.
    sc.AutoSimulate = false;

    % Manually step through the simulation.
    while advance(sc)
        % Determine the access status history for each LEO satellite
        % corresponding to the current SimulationTime.
        acStatusHistory = accessStatus(ac);
        acStatus = acStatusHistory(:,end);

        % Determine the LEO satellites that are visible to the ground
        % station. These are the satellites that will potentially
        % interfere with the ground station at the current simulation
        % time.
        currentInterferingSat = interferingSat(acStatus == true);

        % Determine the direction of the MEO satellite in the body frame of
        % the Uniform Rectangular Array. This is the lookout direction of
        % the array.
        [azdHistory,eldHistory] = aer(rxGs,meoSat,CoordinateFrame='body');
        azd = azdHistory(:,end);
        eld = eldHistory(:,end);

        % Determine the direction of these interfering satellites in
        % the body frame of the Uniform Rectangular Array. These are
        % the directions in which the array must point a null.
        [aznHistory,elnHistory] = aer(rxGs,currentInterferingSat,CoordinateFrame='body');
        azn = aznHistory(:,end);
        eln = elnHistory(:,end);

        % Calculate the steering vectors for lookout direction.
        % Requires Phased Array System Toolbox.
        wd = steervec(getElementPosition(ant)/lambda,[wrapTo180(azd);-eld]);

        % Calculate the steering vector for null directions.
        % Requires Phased Array System Toolbox.
        wn = steervec(getElementPosition(ant)/lambda,[wrapTo180(azn)';-eln']);

        % Compute the response of desired steering at null direction.
        rn = (wn'*wn)\(wn'*wd);

        % Sidelobe canceler - remove the response at null direction.
        w = wd-wn*rn;

        % Assign the weights to the phased array.
        pointAt(rxGs,Weights=w);
    end
end
% 
% Plot Downlink Closure Status Neglecting Interference
% Determine the closure status of the desired downlink from the MEO satellite. 
% The linkStatus function neglects interference from other transmitters. 
% Any time the downlink is closed, the status is true. Otherwise, the status is false. 
% % The status is indicated by 1 and 0, respectively in the plot.
% figure(1)
% subplot(2,2,1)
% [downlinkStatus,t] = linkStatus(downlink);
% plot(t,downlinkStatus,"-g",LineWidth=2);
% xlabel("Time");
% ylabel("Downlink Closure Status");
% title("Link Status as a Function of Time");
% grid on;
% 
% % Calculate Downlink Closure Status with Interference
% % Calculate the downlink closure status with interference by first calculating the MEO downlink 
% % and interference signal power levels at the ground station receiver input using sigstrength. 
% % The locations of received power measurements and losses are illustrated in the ground station 
% % receiver diagram below.
% 
% % Calculate the power at receiver input corresponding to the downlink from
% % the MEO satellite.
% [~,downlinkPowerRxInput] = sigstrength(downlink); % In dBW
% 
% % Calculate the interference power at receiver input corresponding to each
% % LEO satellite.
% [~,interferencePowerRxInput] = sigstrength(lnkInterference); % In dBW
% % Calculate total interfering signal power at the receiver input. Get this quantity by summing 
% % the individual power levels from the interfering LEO satellites in Watts.
% interferencePowerRxInputW = 10.^(interferencePowerRxInput/10); % W
% interferencePowerRxInputSumW = sum(interferencePowerRxInputW); % W
% 
% % Calculate the amount of total interfering signal power that contributes to interference in 
% % the signal bandwidth by following these steps.
% % 
% % 1) Calculate the overlapping portion of the signal bandwidth with the bandwidth of the interferers. 
% % This example considers the transmission power of interfering satellites and the MEO satellite as 
% % constant across the whole bandwidth of respective MEO satellite and interfering satellites.
% % 
% % 2) Calculate the amount of interference power that acts as interference to signal bandwidth.
% % 
% % This diagram shows the power spectral density (PSD) plot, which shows the actual interference 
% % power and modeled interference power when the transmission bandwidth and interfering bandwidth 
% % overlap. The actual interference power is the area occupied by the interference power density 
% % in the overlapped bandwidth region. This actual interference power is then spread across the 
% % entire transmission bandwidth and assumed to be noise-like.
% txBandwidth = 30e6;                                               % In Hz
% interferenceBandWidth = 20e6;                                     % In Hz
% 
% % Get the overlap portion of the interfering bandwidth and the bandwidth of
% % interest. The assumption is to the have same interference power across
% % the whole bandwidth.
% overlapFactor = getOverlapFactor(txMEOFreq,txBandwidth, ...
%     interferenceFreq,interferenceBandWidth);
% 
% % Get the interference power that contributes as interference to the signal
% % of interest from the total interference power
% interferencePowerRxInputActual = interferencePowerRxInputSumW*overlapFactor; % In W
% 
% % Interference is modeled by treating the contribution of interfering signal power in the 
% % overlapped bandwidth as noise. Accordingly, add this quantity to the thermal noise at the 
% % ground station receiver input. Note that the interference and noise power levels must be added 
% % in Watts.
% % Calculate the thermal noise at the ground station receiver input.
% T = HelperGetNoiseTemperature(txMEOFreq,rxGs); % In K
% kb = physconst("Boltzmann");
% thermalNoise = kb*T*txBandwidth;               % In W
% 
% % Calculate the noise plus interference power at the receiver input.
% noisePlusInterferencePowerW = thermalNoise + interferencePowerRxInputActual; % In W
% noisePlusInterferencePower = 10*log10(noisePlusInterferencePowerW);          % In dBW
% 
% 
% % Calculate loss that occurs between the receiver input and the demodulator
% % input.
% rxGsLoss = rxGs.SystemLoss - rxGs.PreReceiverLoss;
% 
% % Calculate C/(N0+I0) at the demodulator input.
% CNoPlusInterference = downlinkPowerRxInput - ...
%     noisePlusInterferencePower + 10*log10(txBandwidth) - rxGsLoss;
% 
% bitRate = txMEOSat.BitRate;
% ebNoPlusInterference = CNoPlusInterference - 10*log10(bitRate) - 60;
% 
% marginWithInterference = ebNoPlusInterference - rxGs.RequiredEbNo;
% % Calculate the downlink closure status with interference. The status is true whenever the 
% % link margin is greater than or equal to 0 dB.
% downlinkStatusWithInterference = marginWithInterference >= 0;
% % Calculate Energy per Bit to Noise Power Spectral Density Ratio
% % Calculate the energy per bit to noise power spectral density ratio (Eb/N0) of the downlink 
% % and interfering links at the demodulator input for analysis later.
% ebnoDownlink = ebno(downlink);            % In dB
% ebnoInterference = ebno(lnkInterference); % In dB
% 
% % Plot Downlink Closure Status with Interference
% % Plot the new downlink closure status that accounts for interference. Compare the new link 
% % status with the previous case when interference was neglected.
% subplot(2,2,2)
% plot(t,downlinkStatusWithInterference,"-r",t,downlinkStatus,"--g",LineWidth=2);
% legend("Interference accounted","Interference neglected");
% xlabel("Time");
% ylabel("Downlink Closure Status");
% title("Link Status as a Function of Time");
% ylim([0 1.2]);
% grid on
% 
% 
% if groundStationAntennaType == "Random Rectangular Array"
%     % Set AutoSimulate to true.
%     sc.AutoSimulate = true;
% 
%     % Set viewer CurrentTime to 10:54 PM.
%     time = datetime(2021,3,17,22,54,0);
%     v.CurrentTime = time;
% 
%     % Calculate the weights and assign them to the array.
%     currentInterferingSat = interferingSat(accessStatus(ac,time) == true);
%     [azd,eld] = aer(rxGs,meoSat,time,CoordinateFrame='body');
%     [azn,eln] = aer(rxGs,currentInterferingSat,time,CoordinateFrame='body');
% 
%     % Requires Phased Array System Toolbox.
%     wd = steervec(getElementPosition(ant)/lambda,[wrapTo180(azd);-eld]);
%     wn = steervec(getElementPosition(ant)/lambda,[wrapTo180(azn)';-eln']);
% 
%     rn = (wn'*wn)\(wn'*wd);
%     w = wd-wn*rn;
%     pointAt(rxGs,Weights=w);
% 
%     % Make the radiation pattern opaque.
%     pattern(rxGs,txMEOFreq, ...
%         Size = 1000000, ...
%         Transparency = 1);
% end
% 
% % Calculate and Plot Carrier to Noise Ratio and Carrier to Noise Plus Interference Ratio
% % Calculate the carrier to noise ratio (CNR) at the demodulator input as follows:
% % Calculate the carrier to noise power spectral density ratio.
% CNoDownlink = ebnoDownlink + 10*log10(bitRate) + 60;
% 
% % Calculate the carrier to noise ratio.
% cByN = CNoDownlink - 10*log10(txBandwidth);
% % Calculate the carrier to noise plus interference ratio (CNIR) at the demodulator input as follows:
% cByNPlusI = CNoPlusInterference - 10*log10(txBandwidth);
% 
% 
% subplot(2,2,3)
% plot(t,cByNPlusI,"-r",t,cByN,"--g",LineWidth=2);
% legend("CNIR", "CNR",Location="south");
% xlabel("Time");
% ylabel("CNR or CNIR (dB)");
% title("CNR and CNIR vs. Time for " + groundStationAntennaType);
% grid on
% 
% % Compare Link Margins with and without Interference
% marginWithoutInterference = ebnoDownlink - rxGs.RequiredEbNo;
% subplot(2,2,4)
% plot(t,marginWithInterference,"-r",t,marginWithoutInterference,"--g",LineWidth=2);
% legend("With interference","Without interference",Location="south");
% xlabel("Time");
% ylabel("Margin (dB)");
% title("Link Margin vs. Time for " + groundStationAntennaType);
% grid on
% 


function overlapFactor = getOverlapFactor(txFreq,txBW,interferenceFreq,interferenceBW)
% getOverlapFactor provides the amount of interference bandwidth overlapped
% with transmission bandwidth

    txFreq_Limits = [txFreq-(txBW/2) txFreq+(txBW/2)];
    interferenceFreq_Limits = [interferenceFreq-(interferenceBW/2) ...
        interferenceFreq+(interferenceBW/2)];
    if (interferenceFreq_Limits(2) < txFreq_Limits(1)) || ...
            (interferenceFreq_Limits(1) > txFreq_Limits(2))
        % If no overlap exists between transmission bandwidth and
        % interfering bandwidth, then overlap factor is 0
        overlapFactor = 0;
    elseif (interferenceFreq_Limits(2) <= txFreq_Limits(2)) && ...
            (interferenceFreq_Limits(1) >= txFreq_Limits(1))
        % If interfering bandwidth lies completely within transmission
        % bandwidth, then overlap factor is 1
        overlapFactor = 1;
    elseif (interferenceFreq_Limits(2) > txFreq_Limits(2)) && ...
            (interferenceFreq_Limits(1) < txFreq_Limits(1))
        % If transmission bandwidth lies completely within interfering
        % bandwidth, then overlap factor is the ratio of transmission
        % bandwidth with that of interference bandwidth
        overlapFactor = txBW/interferenceBW;
    elseif (interferenceFreq_Limits(2) <= txFreq_Limits(2)) && ...
            (interferenceFreq_Limits(1) <= txFreq_Limits(1))
        % If the start edge of transmission bandwidth lies within
        % interfering bandwidth, then overlap factor is the ratio of
        % difference from last edge of interfering bandwidth and first edge
        % of signal bandwidth, with that of interference bandwidth
        overlapFactor = (interferenceFreq_Limits(2)-txFreq_Limits(1))/interferenceBW;
    else
        % If the last edge of transmission bandwidth lies within
        % interfering bandwidth, then overlap factor is the ratio of difference
        % from last edge of signal bandwidth and first edge of interfering
        % bandwidth, with that of interference bandwidth
        overlapFactor = (-interferenceFreq_Limits(1)+txFreq_Limits(2))/interferenceBW;
    end

end

function T = HelperGetNoiseTemperature(f,rx)
%HelperGetNoiseTemperature Obtain the receiver antenna noise temperature
%   T = HelperGetNoiseTemperature(FREQ,RX) returns the antenna noise
%   temperature of the receiver RX, corresponding to the frequency FREQ.
%
%   Example:
%   % Obtain the noise temperature of a receiver.
%
%   % Create a satelliteScenario object.
%   startTime = datetime(2020,5,1,11,36,0);
%   stopTime = startTime + days(1);
%   sampleTime = 60;
%   sc = satelliteScenario(startTime,stopTime,sampleTime);
%
%   % Add a satellite to the scenario.
%   semiMajorAxis = 10000000;             % m
%   eccentricity = 0;
%   inclination = 10;                     % degrees
%   rightAscensionOfAscendingNode = 0;    % degrees
%   argumentOfPeriapsis = 0;              % degrees
%   trueAnomaly = 0;                      % degrees
%   sat = satellite(sc,semiMajorAxis, ...
%       eccentricity, ...
%       inclination, ...
%       rightAscensionOfAscendingNode, ...
%       argumentOfPeriapsis, ...
%       trueAnomaly);
%
%   % Add a receiver to the scenario.
%   rx = receiver(sat);
%
%   % Obtain the noise temperature of the receiver antenna corresponding to
%   % a frequency of 30 GHz.
%   f = 30e9;
%   T = HelperGetNoiseTemperature(f,rx)

%   Copyright 2021 The MathWorks, Inc.

% Retrieve the receiver antenna object
rxAntenna = rx.Antenna;

% Calculate the maximum gain of the antenna
if isa(rxAntenna, 'satcom.satellitescenario.GaussianAntenna')
    g = pattern(rxAntenna, f, 0, 90); % dB
else
    gPattern = pattern(rxAntenna, f); % dB
    g = max(max(gPattern));
end


% Retrieve the receiver antenna gain to noise temperature ratio
% corresponding to the z-axis of the receiver
gByT = rx.GainToNoiseTemperatureRatio;

% Calculate the noise temperature in dBK
T_dB = g - gByT;  % dBK

% Calculate the noise temperature in K
T = 10^(T_dB/10); % K

end
