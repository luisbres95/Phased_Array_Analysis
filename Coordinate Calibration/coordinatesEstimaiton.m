%Coordinates estimation

%General Parameters
fcUHF=435e6;
c = physconst ('LightSpeed');
k_U=2*pi*fcUHF/c;

%Array Configuration 20 Element Array
X1=[0	0	-9.7408	9.1285	-8.8082	0.83718	7.9909	-5.6948	10.947	2.6929	4.571	-3.779	-4.832	6.6344	-5.2893	-2.0828	-0.62662	-11.526	4.6927	7.9423];
Y1=[0	-5.2	-4.6219	-4.5975	3.1818	-10.619	8.6405	-0.98614	0.48161	7.9531	0.65703	8.4631	-5.5095	-8.7405	-10.144	4.3468	11.911	-0.48456	-3.8481	3.7276];
Z1=[-0.68	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0];

E=[X1;Y1;Z1];
%Beamforming
t = (0:1000)';
fsignal = 0.01;
signal_inc = sin(2*pi*fsignal*t);
c = physconst('Lightspeed');
fc = fcUHF;
lambda = c/fc;
incidentAngle=[0;70];
ant=Yagi_UHF(1);

array = phased.ConformalArray(...
'ElementPosition', E,...
'ElementNormal', [0;90] ,...
'Element',ant);
%Beamformed Signal
signal_collect = collectPlaneWave(array,signal_inc,incidentAngle,fc,c);
noise = 0.1*(randn(size(signal_collect)) + 1j*randn(size(signal_collect)));
rx = signal_collect ;
%Steering Vector
% steervec = phased.SteeringVector('SensorArray',array,...
%     'PropagationSpeed',c);
beamformer = phased.PhaseShiftBeamformer('SensorArray',array,...
    'OperatingFrequency',fc,'PropagationSpeed',c,...
    'DirectionSource','Input port','WeightsOutputPort',true);
[y,w] = beamformer(rx,incidentAngle);

%Plotting of one signal
figure(1)
plot(t,real(signal_collect(:,9)),'b')
hold on
plot(t,real(signal_collect(:,10)),'r')
plot(t,real(y),'k')
xlabel('Time (sec)')
ylabel('Amplitude')
legend('Signal at Sensor 9','Signal at Sensor 11','Beamformed Signal of All Antennas')
title('Time Delay Signals','FontSize',15)

% figure(2)
% plot(X1,Y1,'b.');
% % Labeling points by order
% for i = 1:length(X1)
%     text(X1(i)+0.1, Y1(i), num2str(i), 'Color', 'k','FontSize',14);
% end
% 
% xlabel('X-axis [m]');
% ylabel('Y-axis [m]');
% title('Array');

% figure(3)
% pattern(array,fc,-180:1:180,-90:1:90,'PropagationSpeed',c,'Type',...
    % 'powerdb','CoordinateSystem','polar','Weights',w,'ShowLocalCoordinates',false)
% patternElevation(array,fc,0,'PropagationSpeed',c,'Type',...
%     'powerdb','Weights',w)



