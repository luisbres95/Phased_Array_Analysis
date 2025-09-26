function t = FullPatternScan(NameArray,Az,dAz,El,dEl,E,nameAntUHF,Vuhf,arrayUHF,fcUHF,nameAntVHF,Vvhf,arrayVHF,fcVHF,r)
                           
% This function calculates the Full azimuthal scan of an elevation cut for
% Side Lobe levels, it's bandwidth and a 2D radiation pattern view.

c = physconst ('LightSpeed');

for j=1:length(Az)
[SideLobeU(j),indU(j)]= findpeaks(Vuhf(:,j),'NPeaks',1,'SortStr','descend');
bwU(j)=(90-abs(El(indU(j))))*2;
MainLobeU(j) = max(Vuhf(:,j));
BackLobeU(j)=max(Vuhf(1,j));
% % % 
[SideLobeV(j),indV(j)]= findpeaks(Vvhf(:,j),'NPeaks',1,'SortStr','descend');
bwV(j)=(90-abs(El(indV(j))))*2;
MainLobeV(j) = max(Vvhf(:,j));
BackLobeV(j)=max(Vvhf(1,j));
end

[V_phithetaU,phiU,thetaU] = azel2phithetapat(Vuhf,Az,El);

[maxbwU,maxindU]=max(bwU);
AzindBWU=Az(maxindU);
[maxslU,indiU]=max(SideLobeU);
AzindSU=Az(indiU);

[minslU,min_indiU]=min(SideLobeU);
AzindSU_min=Az(min_indiU);

% % % 
[V_phithetaV,phiV,thetaV] = azel2phithetapat(Vvhf,Az,El);
[maxbwV,maxindV]=max(bwV);
AzindBWV=Az(maxindV);
[maxslV,indiV]=max(SideLobeV);
AzindSV=Az(indiV);


% % % 
t = tiledlayout(3,4);
nexttile
skyGU=pi*pow2db(mean(mean(cosd(El)'.*db2pow(Vuhf))))/2;
plot(Az,SideLobeU);
hold on
plot(Az,MainLobeU,'r');
plot(AzindSU,maxslU,'r.','MarkerSize',12)
plot(AzindSU_min,minslU,'r.','MarkerSize',12)
plot(Az,BackLobeU,'g');
plot(Az,MainLobeU-BackLobeU,'b');
plot(Az,MainLobeU-skyGU)
% yline(SPdb,'Color','m')
ylabel('Magnitude [dB]')
ylim([0 (max(MainLobeU)+25)])
xlim([min(Az) max(Az)])
title([nameAntUHF,' Full Az Scan of Elevation Cut Side Lobe Level'])
xlabel('Azimuthal Angle')
legend({['Side Lobe Level | Spread: ',num2str((maxslU-minslU),3),' dBi'],...
    ['Main Lobe Level: ',num2str(max(MainLobeU),3),' dBi = ',num2str(db2pow(max(MainLobeU)),3),' W'],...
    ['Max SL: ',num2str(maxslU,3),' dBi at: ',num2str(AzindSU),'°',' with BW: ',num2str(bwU(indiU)),'°'],...
    ['Min SL: ',num2str(minslU,3),' dBi at: ',num2str(AzindSU_min),'°',' with BW: ',num2str(bwU(min_indiU)),'°'],...
    ['Back Lobe Level: ',num2str(max(BackLobeU),3),' dBi = ',num2str(db2pow(max(BackLobeU)),3),' W'],...
    ['Front to Back Ratio: ',num2str(max(MainLobeU-BackLobeU),3),' dBi'],...
    ['Main Lobe/Sky Gain Average Ratio: ',num2str(mean(MainLobeU-skyGU),3),' dBi']},'NumColumns',2,'FontSize',10)
grid
hold off
% % % 
nexttile
if AzindSU<=0
    ang1U=find(Az==(AzindSU+180));
elseif AzindSU>0
    ang1U=find(Az==(AzindSU-180));
end
theta_1U=deg2rad(El);
theta_2U=-deg2rad(90:dEl:270);
min_tU=[min(Vuhf(:,indiU)) min(Vuhf(:,ang1U))];
max_tU=[max(Vuhf(:,indiU)) max(Vuhf(:,ang1U))];
line1U=min(min_tU):1:maxslU;

polarplot(theta_1U,Vuhf(:,indiU),'b');
title([nameAntUHF,' Elevation Pattern at Az: ',num2str(AzindSU),'°'])
rlim([min(min_tU) (max(max_tU))])
hold on
polarplot(theta_2U,Vuhf(:,ang1U),'b');
polarplot((deg2rad(El(indU(indiU))))*ones(1,length(line1U)),line1U,'r')
polarplot((deg2rad(bwU(indiU)+El(indU(indiU))))*ones(1,length(line1U)),line1U,'r')
hold off

% % % 
[MbwU,MangU]=beamwidth(arrayUHF,fcUHF);
nexttile
plot(Az,bwU)
hold on
plot(AzindBWU,maxbwU,'r.','MarkerSize',12)
yline(MbwU,'Color','m')
legend({'Side Lobe Level Beamwidth',['Max BW: ',num2str(maxbwU),'° at: ',num2str(AzindBWU),'°',' with SL: ',num2str(SideLobeU(maxindU),3),' dBi'],...
    ['Main Lobe Beamwidth: ',num2str(MbwU),'°']})
xlim([min(Az) max(Az)])
ylim([0 (max(bwU)+30)])
title([nameAntUHF,' Full Az Scan of Elevation Cut Side Lobe BW'])
xlabel('Azimuthal Angle')
ylabel('Beamwidth [degrees]')
grid
hold off
% % % 
nexttile
if AzindBWU<=0
    ang2U=find(Az==(AzindBWU+180));
elseif AzindBWU>0
    ang2U=find(Az==(AzindBWU-180));
end
mintU=[min(Vuhf(:,maxindU)) min(Vuhf(:,ang2U))];
maxtU=[max(Vuhf(:,maxindU)) max(Vuhf(:,ang2U))];
line2U=min(mintU):1:SideLobeU(maxindU);

polarplot(theta_1U,Vuhf(:,maxindU),'b');
title([nameAntUHF,' Elevation Pattern at Az: ',num2str(AzindBWU),'°'])
rlim([min(mintU) max(maxtU)])
hold on
polarplot(theta_2U,Vuhf(:,ang2U),'b')
polarplot((deg2rad(El(indU(maxindU))))*ones(1,length(line2U)),line2U,'r')
polarplot((deg2rad(bwU(maxindU)+El(indU(maxindU))))*ones(1,length(line2U)),line2U,'r')
hold off
% % % 
nexttile

[minslV,indiV_min]=min(SideLobeV);
AzindSV_min=Az(indiV_min);

skyGV=pi*pow2db(mean(mean(cosd(El)'.*db2pow(Vvhf))))/2;
plot(Az,SideLobeV);
hold on
plot(Az,MainLobeV,'r');
plot(AzindSV,maxslV,'r.','MarkerSize',12)
plot(AzindSV_min,minslV,'r.','MarkerSize',12)
plot(Az,BackLobeV,'g');
plot(Az,MainLobeV-BackLobeV,'b');
% yline(SPdb,'Color','m')
plot(Az,MainLobeV-skyGV)
ylabel('Magnitude [dB]')
ylim([0 (max(MainLobeV)+25)])
xlim([min(Az) max(Az)])
title([nameAntVHF,' Full Az Scan of Elevation Cut Side Lobe Level'])
xlabel('Azimuthal Angle')
legend({['Side Lobe Level | SL spread: ',num2str((maxslV-minslV),3),' dBi']...
    ,['Main Lobe Level: ',num2str(max(MainLobeV),3),' dBi = ',num2str(db2pow(max(MainLobeV)),3),' W'],...
    ['Max SL: ',num2str(maxslV,3),' dBi at: ',num2str(AzindSV),'°',' with BW: ',num2str(bwV(indiV)),'°'],...
    ['Min SL: ',num2str(minslV,3),' dBi at: ',num2str(AzindSV_min),'°',' with BW: ',num2str(bwV(indiV_min)),'°'],...
    ['Back Lobe Level: ',num2str(max(BackLobeV),3),' dBi = ',num2str(db2pow(max(BackLobeV)),3),' W'],...
    ['Front to Back Ratio: ',num2str(max(MainLobeV-BackLobeV),3)],...
    ['Main Lobe/Sky Gain Average Ratio: ',num2str(mean(MainLobeV-skyGV),3)]},'NumColumns',2,'FontSize',10)
grid
hold off
% % % 
nexttile
if AzindSV<=0
    ang1V=find(Az==(AzindSV+180));
elseif AzindSV>0
    ang1V=find(Az==(AzindSV-180));
end
theta_1V=deg2rad(El);
theta_2V=-deg2rad(90:dEl:270);
min_tV=[min(Vvhf(:,indiV)) min(Vvhf(:,ang1V))];
max_tV=[max(Vvhf(:,indiV)) max(Vvhf(:,ang1V))];
line1V=min(min_tV):1:maxslV;

polarplot(theta_1V,Vvhf(:,indiV),'b');
title([nameAntVHF,' Elevation Pattern at Az: ',num2str(AzindSV),'°'])
rlim([min(min_tV) (max(max_tV))])
hold on
polarplot(theta_2V,Vvhf(:,ang1V),'b');
polarplot((deg2rad(El(indV(indiV))))*ones(1,length(line1V)),line1V,'r')
polarplot((deg2rad(bwV(indiV)+El(indV(indiV))))*ones(1,length(line1V)),line1V,'r')
hold off

% % % 

[MbwV,MangV]=beamwidth(arrayVHF,fcVHF);
nexttile
plot(Az,bwV)
hold on
plot(AzindBWV,maxbwV,'r.','MarkerSize',12)
yline(MbwV,'Color','m')
legend({'Side Lobe Level Beamwidth',['Max BW: ',num2str(maxbwV),'° at: ',num2str(AzindBWV),'°',' with SL: ',num2str(SideLobeV(maxindV),3),' dBi'],...
    ['Main Lobe Beamwidth: ',num2str(MbwV),'°']})
xlim([min(Az) max(Az)])
ylim([0 (max(bwV)+35)])
title([nameAntVHF,' Full Az Scan of Elevation Cut Side Lobe BW'])
xlabel('Azimuthal Angle')
ylabel('Beamwidth [degrees]')
grid
hold off
% % % 
nexttile
if AzindBWV<=0
    ang2V=find(Az==(AzindBWV+180));
elseif AzindBWV>0
    ang2V=find(Az==(AzindBWV-180));
end
mintV=[min(Vvhf(:,maxindV)) min(Vvhf(:,ang2V))];
maxtV=[max(Vvhf(:,maxindV)) max(Vvhf(:,ang2V))];
line2V=min(mintV):1:SideLobeV(maxindV);

polarplot(theta_1V,Vvhf(:,maxindV),'b');
title([nameAntVHF,' Elevation Pattern at Az: ',num2str(AzindBWV),'°'])
rlim([min(mintV) max(maxtV)])
hold on
polarplot(theta_2V,Vvhf(:,ang2V),'b')
polarplot((deg2rad(El(indV(maxindV))))*ones(1,length(line2V)),line2V,'r')
polarplot((deg2rad(bwV(maxindV)+El(indV(maxindV))))*ones(1,length(line2V)),line2V,'r')
hold off
% % % 
nexttile
plot(E(1,:),E(2,:),'.','MarkerSize',12)
title(['Array Configuration for: ',NameArray,' with R: ',num2str(r),' m'])
xlabel('X [m]')
ylabel('Y [m]')
grid
% % % 

% % % 
nexttile
V_newU=[V_phithetaU(:,1:181),V_phithetaV(:,1:181)];
imagesc([phiU(1:181),phiU(1:181)],thetaU,V_newU)
axis xy
axis equal
axis tight
xlabel('Phi Azimuth (deg)')
ylabel('Theta Elevation (deg)')
% xlim([0 180])
title(['2D Radiation Pattern View for ',nameAntUHF,'/',nameAntVHF])
colormap('turbo');
colorbar
% % % 
Theta=El;
Phi=Az;
absVuhf=Vuhf-ones(length(El),length(Az))*(min(min(Vuhf))-1);
[phi,theta]=meshgrid(Phi,Theta);
x=absVuhf.*cosd(theta).*cosd(phi);
y=absVuhf.*cosd(theta).*sind(phi);
z=absVuhf.*sind(theta);
nexttile
surf(x,y,z,'EdgeColor','flat');
title('UHF')
colormap turbo
nexttile
absVvhf=Vvhf-ones(length(El),length(Az))*(min(min(Vvhf))-1);
x1=absVvhf.*cosd(theta).*cosd(phi);
y1=absVvhf.*cosd(theta).*sind(phi);
z1=absVvhf.*sind(theta);
surf(x1,y1,z1,'EdgeColor','flat');
title('VHF')
colormap turbo

%%%%%
t.TileSpacing = 'compact';
t.Padding = 'compact';


title(t,['Full Analysis for ',nameAntUHF,'/',nameAntVHF,' Antenna Array'])
% % % 






end