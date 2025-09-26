%Main Lobe and SideLobe Iteration
clear; clear all.; clc;
%General Parameters
c=physconst('LightSpeed');
fcUHF=435e6;
fcVHF=145e6;
lbUHF=c/fcUHF;
lbVHF=c/fcVHF;
%%%Coordinates for UHF antenna
Xuhf=[0 1]*lbUHF;
Yuhf=zeros(1,length(Xuhf));
Zuhf=Yuhf;
Euhf=[Xuhf;Yuhf;Zuhf];
%%%Coordinates for VHF antenna
Xvhf=[0 1]*lbVHF;
Yvhf=zeros(1,length(Xvhf));
Zvhf=Yvhf;
Evhf=[Xvhf;Yvhf;Zvhf];
%%%UHF reception and transmission spectra
antUHF_0=crossYagi_UHF(0,60,0);
antUHF_45=crossYagi_UHF(0,60,45);
antUHF_90=crossYagi_UHF(0,60,90);


arrayUHF_0 = conformalArray('Element',antUHF_0,'ElementPosition',Euhf','Reference','feed');
arrayUHF_45 = conformalArray('Element',antUHF_45,'ElementPosition',Euhf','Reference','feed');
arrayUHF_90 = conformalArray('Element',antUHF_90,'ElementPosition',Euhf','Reference','feed');

figure(1)
show(arrayUHF_0)
figure(2)
show(arrayUHF_45)
figure(3)
show(arrayUHF_90)


% % Write STL file
% stlwrite(antUHF_0,'yagiAntenna1.stl');
%% d
sparU_0= sparameters(arrayUHF_0,linspace(420e6,450e6,50),50);
sparU_45= sparameters(arrayUHF_45,linspace(420e6,450e6,50),50);
sparU_90= sparameters(arrayUHF_90,linspace(420e6,450e6,50),50);

k = 3;
figure(4)
rs_U_0 = rfplot(sparU_0, 1, 1, 'db');
rs_U_0.LineWidth = k;
rs_U_0.Color='b';
rs_U_0.LineStyle="-";
hold on
ts_U_0 = rfplot(sparU_0, 1, 2, 'db');
ts_U_0.LineWidth = k;
ts_U_0.Color='b';
ts_U_0.LineStyle="-.";

rs_U_45= rfplot(sparU_45, 1, 1, 'db');
rs_U_45.LineWidth = k;
rs_U_45.Color='r';
rs_U_45.LineStyle="-";
%
ts_U_45 = rfplot(sparU_45, 1, 2, 'db');
ts_U_45.LineWidth = k;
ts_U_45.Color='r';
ts_U_45.LineStyle="-.";

rs_U_90 = rfplot(sparU_90, 1, 1, 'db');
rs_U_90.LineWidth = k;
rs_U_90.Color="g";
rs_U_90.LineStyle="-";
%
ts_U_90 = rfplot(sparU_90, 1, 2, 'db');
ts_U_90.LineWidth = k;
ts_U_90.Color="g";
ts_U_90.LineStyle="-.";

legend({['Reception Spectra: 0',char(176)],['Transmission Spectra: 0',char(176)],...
    ['Reception Spectra 45',char(176)],['Transmission Spectra 45',char(176)],...
    ['Reception Spectra 90',char(176)],['Transmission Spectra 90',char(176)]});
grid on
hold off
%% d
%%VHF reception and transmission spectra
antVHF_0=crossYagi_VHF(0,60,0);
antVHF_45=crossYagi_VHF(0,60,45);
antVHF_90=crossYagi_VHF(0,60,90);

% stlwrite(antVHF_0,'yagiAntVHF.stl');
%% d
arrayVHF_0 = conformalArray('Element',antVHF_0,'ElementPosition',Evhf','Reference','feed');
sparV_0= sparameters(arrayVHF_0,linspace(130e6,150e6,50),50);

arrayVHF_45 = conformalArray('Element',antVHF_45,'ElementPosition',Evhf','Reference','feed');
sparV_45= sparameters(arrayVHF_45,linspace(130e6,150e6,50),50);

arrayVHF_90 = conformalArray('Element',antVHF_90,'ElementPosition',Evhf','Reference','feed');
sparV_90= sparameters(arrayVHF_90,linspace(130e6,150e6,50),50);

figure(5)
rs_V_0 = rfplot(sparV_0, 1, 1, 'db');
rs_V_0.LineWidth = k;
rs_V_0.Color='b';
rs_V_0.LineStyle="-";
hold on
ts_V_0 = rfplot(sparV_0, 1, 2, 'db');
ts_V_0.LineWidth = k;
ts_V_0.Color='b';
ts_V_0.LineStyle="-.";

rs_V_45= rfplot(sparV_45, 1, 1, 'db');
rs_V_45.LineWidth = k;
rs_V_45.Color='r';
rs_V_45.LineStyle="-";
%
ts_V_45 = rfplot(sparV_45, 1, 2, 'db');
ts_V_45.LineWidth = k;
ts_V_45.Color='r';
ts_V_45.LineStyle="-.";

rs_V_90 = rfplot(sparV_90, 1, 1, 'db');
rs_V_90.LineWidth = k;
rs_V_90.Color="g";
rs_V_90.LineStyle="-";
%
ts_V_90 = rfplot(sparV_90, 1, 2, 'db');
ts_V_90.LineWidth = k;
ts_V_90.Color="g";
ts_V_90.LineStyle="-.";

legend({['Reception Spectra: 0',char(176)],['Transmission Spectra: 0',char(176)],...
    ['Reception Spectra 45',char(176)],['Transmission Spectra 45',char(176)],...
    ['Reception Spectra 90',char(176)],['Transmission Spectra 90',char(176)]});
grid on
hold off
