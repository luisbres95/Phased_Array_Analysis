%Main Lobe and SideLobe Iteration
clear; clear all.; clc;
%General Parameters
c=physconst('LightSpeed');
fcUHF=435e6;
fcVHF=145e6;
lbUHF=c/fcUHF;
lbVHF=c/fcVHF;
%%%Coordinates for UHF antenna
Xuhf1=[0 0.6]*lbUHF; Xuhf2=[0 1]*lbUHF; Xuhf3=[0 1.5]*lbUHF; 
Yuhf=zeros(1,length(Xuhf1));
Zuhf=Yuhf;
Euhf1=[Xuhf1;Yuhf;Zuhf]; Euhf2=[Xuhf2;Yuhf;Zuhf]; Euhf3=[Xuhf3;Yuhf;Zuhf];
%%%Coordinates for VHF antenna
Xvhf1=[0 0.6]*lbVHF; Xvhf2=[0 1]*lbVHF; Xvhf3=[0 1.5]*lbVHF;
Yvhf=zeros(1,length(Xvhf1));
Zvhf=Yvhf;
Evhf1=[Xvhf1;Yvhf;Zvhf]; Evhf2=[Xvhf2;Yvhf;Zvhf]; Evhf3=[Xvhf3;Yvhf;Zvhf];
%%%UHF reception and transmission spectra
antUHF_90=crossYagi_UHF(90,-45,0);

arrayUHF_0 = conformalArray('Element',antUHF_90,'ElementPosition',Euhf1','Reference','feed');
sparU_0= sparameters(arrayUHF_0,linspace(420e6,450e6,50),50);

arrayUHF_45 = conformalArray('Element',antUHF_90,'ElementPosition',Euhf2','Reference','feed');
sparU_45= sparameters(arrayUHF_45,linspace(420e6,450e6,50),50);

arrayUHF_90 = conformalArray('Element',antUHF_90,'ElementPosition',Euhf3','Reference','feed');
sparU_90= sparameters(arrayUHF_90,linspace(420e6,450e6,50),50);


%%
%%VHF reception and transmission spectra
antVHF_90=crossYagi_VHF(90,-45,0);



arrayVHF_0 = conformalArray('Element',antVHF_90,'ElementPosition',Evhf1','Reference','feed');
sparV_0= sparameters(arrayVHF_0,linspace(130e6,150e6,50),50);

arrayVHF_45 = conformalArray('Element',antVHF_90,'ElementPosition',Evhf2','Reference','feed');
sparV_45= sparameters(arrayVHF_45,linspace(130e6,150e6,50),50);

arrayVHF_90 = conformalArray('Element',antVHF_90,'ElementPosition',Evhf3','Reference','feed');
sparV_90= sparameters(arrayVHF_90,linspace(130e6,150e6,50),50);



%%
k = 3;
figure(1)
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
title('Reception & Transmission Spectra for UHF Antennas')
legend({'Reception Spectra: 0.6 \lambda','Transmission Spectra: 0.6 \lambda',...
    'Reception Spectra: 1.0 \lambda','Transmission Spectra: 1.0 \lambda',...
    'Reception Spectra: 1.5 \lambda','Transmission Spectra: 1.5 \lambda'});
grid on
hold off
figure(2)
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
title('Reception & Transmission Spectra for VHF Antennas')
legend({'Reception Spectra: 0.6 \lambda','Transmission Spectra: 0.6 \lambda',...
    'Reception Spectra: 1.0 \lambda','Transmission Spectra: 1.0 \lambda',...
    'Reception Spectra: 1.5 \lambda','Transmission Spectra: 1.5 \lambda'},"Location","northwest");
grid on
hold off
%%