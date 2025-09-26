%Main Lobe and SideLobe Iteration
clear; clear all.; clc;
%General Parameters
theta = linspace(-90, 90, 361); % Elevation angles from 0 to 180 degrees
phi = linspace(-180, 180, 361); % Azimuth angles from 0 to 360 degrees
dAz=1;
dEl=0.5;
Az=-180:dAz:180;
El=-90:dEl:90;
fcVHF=145e6;
c = physconst ('LightSpeed');
k_V=2*pi*fcVHF/c;
load Ant_VHF.mat AntVHF


%Uniform Array
Coord_uni=[0 3 6 9 0 3 6 9 0 3 6 9 0 3 6 9 0 3 6 9;...
                0 0 0 0 3 3 3 3 6 6 6 6 9 9 9 9 12 12 12 12;...
                0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0];
x20=Coord_uni(1,:);
y20=Coord_uni(2,:);
z20=Coord_uni(3,:);
%Array Factor and properties for 20 element array

Az_Mech=0; %Mechanical Azimuthal Steering
Az_Elec=0; %Electronic Azimuthal Steering
Az_st_ind=find(Az==Az_Elec);
%Quantities to iterize
%%%
El_Elec=zeros(1,90);
AF20=zeros(length(phi),length(theta));
El_Mech=zeros(1,90);
ax=zeros(3,3);
NewAntVHF=zeros(length(phi),length(theta));
NewAntVHF_l=NewAntVHF;
pat20=AF20;
V20=pat20;
SideLobe20=zeros(90,length(Az));
MainLobe20=SideLobe20;
ML_series=zeros(1,90);
SL_series=zeros(1,90);
ind20=SideLobe20;
bw20=ind20;
skyG=zeros(1,90);
Spread=skyG;
SLmax=skyG;
FWHM=zeros(90,length(Az));
Omegahp=skyG;
Fmean=skyG;
Fdiff=skyG;
MLC_avg_dB=skyG;
for i=1:91
    El_Elec(i)=91-i;  %Electronic Elevation Steering
    El_Mech(i)=91-i;  %Mechanical Elevation Steering
    ax(:,:,i) = rotz(Az_Mech)*roty(90-El_Mech(i));%axis of rotation for mech steering
    NewAntVHF(:,:,i) = rotpat(AntVHF,Az,El,ax(:,:,i));%new antenna rotation
    NewAntVHF_l(:,:,i)=10.^(NewAntVHF(:,:,i)/10);
    AF20(:,:,i)=arrayFm(k_V,x20,y20,z20,phi,theta,Az_Elec,El_Elec(i)); %array factor calculation
    pat20(:,:,i)= AF20(:,:,i).*NewAntVHF_l(:,:,i);
    V20(:,:,i)=10*log10(pat20(:,:,i));
    
    MLS_data = MSL_extractor(V20(:,:,i),Az_Elec,El_Elec(i),Az,El,y20);
    SLhp_data = SLhalfpower(V20(:,:,i), Az, Az_Elec, El, El_Elec(i), y20);

    MainLobe20(i, :) = MLS_data.MainLobe;
    SideLobe20(i, :) = MLS_data.SideLobe;
    ind20(i, :) = MLS_data.ind;
    bw20(i, :) = MLS_data.bw;
    FWHM(i, :) = MLS_data.FWHM;
    skyG(i) = MLS_data.skyG;
    Omegahp(i)=SLhp_data.Omega_sidelobe;
    MLC_avg_dB(i)=SLhp_data.MLC_avg_dB;
    
    ML_series(i)=MainLobe20(i,Az_st_ind);
    SL_series(i)=10*log10(mean(10.^(SideLobe20(i,:)/10)));
    
    SLmax(i)=max(SideLobe20(i,:));
    Fmean(i)=mean(FWHM(i,:));
    
    i=i+1
end


figure(1)
plot(1:91, ML_series,'-','Color', 'r', 'LineWidth', 2)
hold on
plot(1:91, SL_series,'-','Color', 'b', 'LineWidth', 2)
plot(1:91, MLC_avg_dB,'-','Color', 'm', 'LineWidth', 2)
plot(1:91, SLmax, '-', 'Color', [0.5, 0, 0.5], 'LineWidth', 2) 
plot(1:91, Fmean, '-', 'Color', 'g', 'LineWidth', 2)
plot(1:91, Omegahp, '-', 'Color', 'c', 'LineWidth', 2)



ylim([0 max(ML_series)+11])
xlim([1 90])
grid
xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
% title('Main Lobe and Side Lobe Electronic Steering Sweep','FontSize',15)
xlabel('Elevation Steering Angle [\circ]','FontSize',15)
ylabel('Amplitude','FontSize',15)
legend({'ML [dBi]',...
    '\langleSL(\phi)\rangle [dBi]',...
    '\langleBP(\theta,\phi)\rangle [dBi]',...
    'SL_{max} [dBi]',...
    'BW_{HP} [\circ]', '\Omega_{SL>HP} [sr]'}, ...
    "Location", "northeast", "FontSize", 10,NumColumns=2)
hold off
save('Uni_EM_Uni_V.mat',"ML_series","SL_series","MLC_avg_dB","SLmax","Fmean","Omegahp")
%%
figure(2);

for angle = 1:90
    clf; % Clears the entire figure, preventing overlapping plots
    
    Vuhf = V20(:,:,angle);
    CBPslicePlotter(Vuhf, Az, El, dEl, 0, 'b'); 
    title(sprintf('\\theta Steering Angle = %d°', 91-angle));
    drawnow; % Force MATLAB to update the figure
    
    % % Capture the current figure as an image
    % frame = getframe(gcf);
    % im = frame2im(frame);           % Convert frame to image
    % [imind, cm] = rgb2ind(im, 256); % Convert image to indexed color

    % % Write to GIF file
    % if angle == 1
    %     imwrite(imind, cm, filename, 'gif', 'Loopcount', inf, 'DelayTime', 0.1);
    % else
    %     imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 0.1);
    % end
end
