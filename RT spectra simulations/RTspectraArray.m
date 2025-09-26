%Main Lobe and SideLobe Iteration
clear; clear all.; clc;
%Random Array
minDist=3;
N20=19;
r20=10;
% [X1,Y1]=GPR(N20,r20,minDist);  
% [X1,Y1] = pseudoPoints(N20,r20,minDist,0,0);
% Z1=zeros(1,length(X1));
%Uniform Array
% Coord_uni=[0 3 6 9 0 3 6 9 0 3 6 9 0 3 6 9 0 3 6 9;...
%                 0 0 0 0 3 3 3 3 6 6 6 6 9 9 9 9 12 12 12 12;...
%                 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0];
% x20=Coord_uni(1,:);
% y20=Coord_uni(2,:);
% z20=Coord_uni(3,:);
c=physconst('LightSpeed');
fcUHF=435e6;
fcVHF=145e6;
lbUHF=c/fcUHF;
lbVHF=c/fcVHF;

Xuhf=[0 0.6 1 1.5 2 2.5]*lbUHF;
Yuhf=zeros(1,length(Xuhf));
Zuhf=Yuhf;
Euhf=[Xuhf;Yuhf;Zuhf];



[~,antUHF1,~,~]=crossYagi_UHF(90,-45);


arrayUHF = conformalArray('Element',antUHF1,'ElementPosition',Euhf','Reference','feed');
figure(1)
show(arrayUHF)
sparU = sparameters(arrayUHF,linspace(420e6,450e6,50),50);
k = 3;
figure(2)
rf_s11U = rfplot(sparU, 1, 1, 'db');
rf_s11U.LineWidth = k;
legend_strU{1} = 'S_{11}: Reception';
hold on
for i = 2:length(Xuhf)
    rfU = rfplot(sparU, 1, i, 'db');
    rfU.LineWidth = k;
    legend_strU{i} = sprintf('S_{%d%d}: Transmission', 1, i);
end
% Plot S11 separately for reception
legend(legend_strU)
grid on
hold off

[~,antVHF1,~,~]=crossYagi_VHF(90,-45);


Xvhf=[0 0.6 1 1.5 2 2.5]*lbVHF;
Yvhf=zeros(1,length(Xvhf));
Zvhf=Yvhf;
Evhf=[Xvhf;Yvhf;Zvhf];

VV = conformalArray('Element',antVHF1,'ElementPosition',Evhf','Reference','feed');
figure(3)
show(VV)
% 
sparV = sparameters(VV,linspace(130e6,150e6,50),50);
figure(4)
rf_s11V = rfplot(sparV, 1, 1, 'db');
rf_s11V.LineWidth = k;
legend_strV{1} = 'S_{11}: Reception';
hold on
for i = 2:length(Xvhf)
    rfV = rfplot(sparV, 1, i, 'db');
    rfV.LineWidth = k;
    legend_strV{i} = sprintf('S_{%d%d}: Transmission', 1, i);
end
% Plot S11 separately for reception
legend(legend_strV)
grid on
hold off
% %% Reflection calculations 
% figure(5)
% rf_s11U1 = rfplot(sparU, 1, 1, 'db');
% rf_s11U1.LineWidth = k;
% legend_strU1 = cell(20, 1);
% % legend_strU{1} = 'S_{11}: Reception';
% legend_strU1{1} = char(rf_s11U1.DisplayName);
% hold on
% for i = 2:20
%     rfU1 = rfplot(sparU, i, i, 'db');
%     rfU1.LineWidth = k;
%     legend_strU1{i} = sprintf('S_{%d%d}: Reception', i, i);
% 
% end
% % Plot S11 separately for reception
% legend(legend_strU1)
% grid on
% hold off
% 
% figure(6)
% rf_s11V1 = rfplot(sparV, 1, 1, 'db');
% rf_s11V1.LineWidth = k;
% legend_strV1 = cell(20, 1);
% % legend_strV1{1} = 'S_{11}: Reception';
% legend_strV1{1} = char(rf_s11V1.DisplayName);
% hold on
% for i = 2:20
%     rfV1 = rfplot(sparV, i, i, 'db');
%     rfV1.LineWidth = k;
%     legend_strV1{i} = sprintf('S_{%d%d}: Reception', i, i);
% 
% end
% % Plot S11 separately for reception
% legend(legend_strV1)
% grid on
% hold off
