%General code for beam pattern analysis
%Array BaseLine Study
%Copyright 2024 Luis Mario Bres Castro

%This code computes the following results for UHF/VHF phased array
%antennas:
%-Side Lobe Angular Magnitude (SL values of elevation cut beam pattern
%across azimuth domain.
%-Side Lobe angular beam width across azimuth domain
%-Beam pattern elevation cut slice


clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'
%General Parameters
Az_Elec=0; %Electronic Azimuthal Steering Angle
El_Elec=90;  %Electronic Elevation Steering Angle
Az_Mech=0; %Mechanical Azimuthal Steering Angle
El_Mech=90;  %Mechanical Elevation Steering Angle
theta = linspace(-90, 90, 361); % Elevation angles 
phi = linspace(-180, 180, 361); % Azimuth angles 
dAz=1; %azimuith array step
dEl=0.5; %elevation array step
Az=-180:dAz:180; %azimuth array
El=-90:dEl:90; %elevation array
fcUHF=435e6;%UHF resonant frequency
fcVHF=145e6;%VHF resonant frequency
c = physconst ('LightSpeed');%speed of light
k_U=2*pi*fcUHF/c;%UHF wave number
k_V=2*pi*fcVHF/c;%VHF wave number
load Ant_UHF.mat AntUHF  %yagi-UHF single antenna beam pattern
load Ant_VHF.mat AntVHF  %yagi-VHF single antenna beam pattern


ax = rotz(Az_Mech)*roty(90-El_Mech); %axis parameter for rotation
NewAntUHF = rotpat(AntUHF,Az,El,ax); %new rotated beam pattern
NewAntUHF_l = 10.^(NewAntUHF/10);%rotated beam pattern in linear scale

NewAntVHF=rotpat(AntVHF,Az,El,ax); %axis parameter for rotation
NewAntVHF_l = 10.^(NewAntVHF/10); %new rotated beam pattern
Az_st_ind=find(Az==Az_Elec); %rotated beam pattern in linear scale

%Array distributions trials for random array


%fixed Parameters
N=20; %number of elements
z=zeros(1,20);
ite=10;%number of iterations
%Quantities to iterize
%%%
x=zeros(1,20,ite);
y=zeros(1,20,ite);
mD=zeros(1,ite);
r=zeros(1,ite);
%UHF parameters initialization
AFuhf=zeros(length(phi),length(theta));
Vuhf=AFuhf;
SideLobeU=zeros(ite,length(Az));
MainLobeU=SideLobeU;
ML_series_U=zeros(1,ite);
SL_series_U=zeros(1,ite);
bw_U=zeros(1,ite);
skyG_U=zeros(1,ite);
% SLhpU=skyG_U;
MLC_U=skyG_U;
OmegahpU=skyG_U;
SLmax_U=skyG_U;
FWHM_U=zeros(ite,length(Az));
Fmean_U=skyG_U;
%VHF parameters initialization
AFvhf=zeros(length(phi),length(theta));
Vvhf=AFvhf;
SideLobeV=zeros(ite,length(Az));
MainLobeV=SideLobeV;
ML_series_V=zeros(1,ite);
SL_series_V=zeros(1,ite);
bw_V=zeros(1,ite);
skyG_V=zeros(1,ite);
% SLhpV=skyG_V;
OmegahpV=skyG_V;
MLC_V=skyG_V;
SLmax_V=skyG_V;
FWHM_V=zeros(ite,length(Az));
Fmean_V=skyG_V;

for i=1:10
    %Coordinates calculation iteration (Same for UHF and VHF arrays)
    mD(i)=3*i;%minimum distance between antennas
    r(i)=10*i; %array radius baseline
    [x(:,:,i),y(:,:,i)]=GPR(N,r(i),mD(i));  %coordinates of array
    %UHF array parameters
    AFuhf(:,:,i)=arrayFm(k_U,x(:,:,i),y(:,:,i),z,phi,theta,Az_Elec,El_Elec); %array factor calculation
    Vuhf(:,:,i)=10*log10(AFuhf(:,:,i).*NewAntUHF_l);
    MLS_dataU= MSL_extractor(Vuhf(:,:,i),Az_Elec,El_Elec,Az,El,y(:,:,i));
    SLhp_dataU = SLhalfpower(Vuhf(:,:,i), Az, Az_Elec, El, El_Elec, y(:,:,i));

    MainLobeU(i, :) = MLS_dataU.MainLobe;
    SideLobeU(i, :) = MLS_dataU.SideLobe;
    
    
    FWHM_U(i, :) = MLS_dataU.FWHM;
    skyG_U(i) = MLS_dataU.skyG;
    % SLhpU(i)=SLhp_dataU.SLhp_sum;
    OmegahpU(i)=SLhp_dataU.Omega_sidelobe;
    MLC_U(i)=SLhp_dataU.MLC_avg_dB;

    ML_series_U(i)=MainLobeU(i,Az_st_ind);
    SL_series_U(i)=10*log10(mean(10.^(SideLobeU(i,:)/10)));
    
    SLmax_U(i)=max(SideLobeU(i,:));
    Fmean_U(i)=mean(FWHM_U(i,:));

    %VHF array parameters
    AFvhf(:,:,i)=arrayFm(k_V,x(:,:,i),y(:,:,i),z,phi,theta,Az_Elec,El_Elec); %array factor calculation
    Vvhf(:,:,i)=10*log10(AFvhf(:,:,i).*NewAntVHF_l);
    MLS_dataV = MSL_extractor(Vvhf(:,:,i),Az_Elec,El_Elec,Az,El,y(:,:,i));
    SLhp_dataV = SLhalfpower(Vvhf(:,:,i), Az, Az_Elec, El, El_Elec, y(:,:,i));
    MainLobeV(i, :) = MLS_dataV.MainLobe;
    SideLobeV(i, :) = MLS_dataV.SideLobe;
    
    
    FWHM_V(i, :) = MLS_dataV.FWHM;
    skyG_V(i) = MLS_dataV.skyG;
    % SLhpV(i)=SLhp_dataV.SLhp_sum;
    OmegahpV(i)=SLhp_dataV.Omega_sidelobe;
    MLC_V(i)=SLhp_dataV.MLC_avg_dB;
    ML_series_V(i)=MainLobeV(i,Az_st_ind);
    SL_series_V(i)=10*log10(mean(10.^(SideLobeV(i,:)/10)));
    
    SLmax_V(i)=max(SideLobeV(i,:));
    Fmean_V(i)=mean(FWHM_V(i,:));
    
    i
end

%%
figure(1)
subplot(2,1,1)
plot(r,ML_series_U,'r','LineWidth',2)
hold on
plot(r,SL_series_U,'b','LineWidth',2)
plot(r,SLmax_U,'c','LineWidth',2)
plot(r,Fmean_U,'g','LineWidth',2)
plot(r,MLC_U,'m','LineWidth',2)
% plot(r,SLhpU,'LineWidth',2)
plot(r,OmegahpU,'LineWidth',2)

grid
xlim([min(r) max(r)])
ylim([-1 40])
% title('UHF Array Baseline Study','FontSize',15)
xlabel('Array Baseline Radius [m]','FontSize',15)
ylabel('Amplitude','FontSize',15)
legend({'ML [dBi]','\langleSL(\phi)\rangle [dBi]','SL_{max} [dBi]'...
    ,'BW_{HP} [\circ]','MLC ratio [dBi]','\Omega_{SL>HP} [sr]'},...
    "Location","northeast","FontSize",10,"NumColumns",3);
hold off
% figure(2)
subplot(2,1,2)
plot(r,ML_series_V,'r','LineWidth',2)
hold on
plot(r,SL_series_V,'b','LineWidth',2)
plot(r,SLmax_V,'c','LineWidth',2)
plot(r,Fmean_V,'g','LineWidth',2)
plot(r,MLC_V,'m','LineWidth',2)
% plot(r,SLhpV,'LineWidth',2)
plot(r,OmegahpV,'LineWidth',2)
grid
xlim([min(r) max(r)])
ylim([-1 40])
% title('VHF Array Baseline Study','FontSize',15)
xlabel('Array Baseline Radius [m]','FontSize',15)
ylabel('Amplitude','FontSize',15)
legend({'Main Lobe [dBi]','SL mean [dBi]','SL max [dBi]'...
    ,'FWHM [\circ]','MLC ratio [dBi]','\Omega_{SL>HP} [sr]'},...
    "Location","northeast","FontSize",10,"NumColumns",3);
hold off

 % save('Rand_ABRA.mat',"ML_series_U","SL_series_U","MLC_U","SLmax_U","Fmean_U","OmegahpU",...
      % "ML_series_V","SL_series_V","MLC_V","SLmax_V","Fmean_V","OmegahpV")

%%
filename = 'ABRA.gif';
figure(3);
theta_p = linspace(0, 2*pi, 361); % Full circle angles
for i = 1:10
    
    clf;
    
    CBPslicePlotter(Vuhf(:,:,i), Az, El, dEl, 0, 'b'); 
    hold on
    title(sprintf('Minimum Distance = %d m | Array Baseline Radius = %d m', mD(i), r(i)));
    MLhp(i) = 10*log10(0.5*10.^((ML_series_U(i))/10)); % Calculate MLhp
    radius(i,:) = MLhp(i) .* ones(size(theta_p)); % Constant radius for the circle
    polarplot(theta_p, radius(i,:), 'r', 'LineWidth', 0.1) % Plot the half-power circle
    hold off
    drawnow;

    frame = getframe(gcf);
    im = frame2im(frame);
    [imind, cm] = rgb2ind(im, 256);

    % Ensuring consistent delay for all frames
    if i == 1
        imwrite(imind, cm, filename, 'gif', 'LoopCount', inf, 'DelayTime', 1);
    else
        imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 1);
    end
end
%%
filename = 'ABRAvhf.gif';
figure(3);
theta_p = linspace(0, 2*pi, 361); % Full circle angles
for i = 1:10
    
    clf;
    
    CBPslicePlotter(Vvhf(:,:,i), Az, El, dEl, 0, 'b'); 
    hold on
    title(sprintf('Minimum Distance = %d m | Array Baseline Radius = %d m', mD(i), r(i)));
    MLhp(i) = 10*log10(0.5*10.^((ML_series_V(i))/10)); % Calculate MLhp
    radius(i,:) = MLhp(i) .* ones(size(theta_p)); % Constant radius for the circle
    polarplot(theta_p, radius(i,:), 'r', 'LineWidth', 0.1) % Plot the half-power circle
    hold off
    drawnow;

    frame = getframe(gcf);
    im = frame2im(frame);
    [imind, cm] = rgb2ind(im, 256);

    % Ensuring consistent delay for all frames
    if i == 1
        imwrite(imind, cm, filename, 'gif', 'LoopCount', inf, 'DelayTime', 1);
    else
        imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 1);
    end
end
%%
filename = 'ABRA_coord.gif';
figure(4);

N=20;

for i = 1:10
    
    clf;
    %Coordinates calculation iteration (Same for UHF and VHF arrays)
    mD=3*i;%minimum distance between antennas
    r=10*i; %array radius baseline
    [x,y]=GPR(N,r,mD);  %coordinates of array
    plot(x,y,'b.')
    title('Array Baseline Radius Analysis')
    ylabel('Y axis [m]')
    xlabel('X axis [m]')
    xlim([-100 100])
    ylim([-100 100])
    title(sprintf('Minimum Distance = %d m | Array Baseline Radius = %d m', mD, r));
    drawnow;

    frame = getframe(gcf);
    im = frame2im(frame);
    [imind, cm] = rgb2ind(im, 256);

    % Ensuring consistent delay for all frames
    if i == 1
        imwrite(imind, cm, filename, 'gif', 'LoopCount', inf, 'DelayTime', 1);
    else
        imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 1);
    end
end