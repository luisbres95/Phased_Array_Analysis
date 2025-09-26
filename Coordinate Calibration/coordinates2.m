r=2;
Coord_RF1=[0,0,4.57,-2.08,4.69,-3.77,2.69,-5.69,-4.83,7.94,0.83,6.63,;...
           0,-5.2,0.657,4.34,-3.84,8.46,7.95,-0.98,-5.5,3.94,-10.61,-8.74];
Coord_RF2=[-0.62,-8.8,-11.52,-9.74,-5.28,9.12,10.94,7.99,;...
           11.91,3.18,-0.48,-4.62,-10.14,-4.59,0.48,9.64];

Coord_susp11=[Coord_RF1(1,:)+r*cosd(0)*ones(1,12),Coord_RF2(1,:)+r*cosd(0)*ones(1,8);...
            Coord_RF1(2,:)+sind(0)*ones(1,12),Coord_RF2(2,:)+sind(0)*ones(1,8)];
Coord_susp22=[Coord_RF1(1,:)+r*cosd(135)*ones(1,12),Coord_RF2(1,:)+r*cosd(135)*ones(1,8);...
            Coord_RF1(2,:)+r*sind(135)*ones(1,12),Coord_RF2(2,:)+r*sind(135)*ones(1,8)];
Coord_susp33=[Coord_RF1(1,:)+r*cosd(225)*ones(1,12),Coord_RF2(1,:)+r*cosd(225)*ones(1,8);...
            Coord_RF1(2,:)+1.5*sind(225)*ones(1,12),Coord_RF2(2,:)+1.5*sind(225)*ones(1,8)];
Coord_susp1a=[Coord_RF1(1,:)+r*cosd(0)*ones(1,12);Coord_RF1(2,:)+sind(0)*ones(1,12)];
Coord_susp2a=[Coord_RF1(1,:)+r*cosd(135)*ones(1,12);Coord_RF1(2,:)+r*sind(135)*ones(1,12)];
Coord_susp3a=[Coord_RF1(1,:)+r*cosd(225)*ones(1,12);Coord_RF1(2,:)+1.5*sind(225)*ones(1,12)];

figure
hold on
plot(Coord_RF1(1,:),Coord_RF1(2,:),'b.','MarkerSize',12)
% plot(Coord_RF2(1,:),Coord_RF2(2,:),'b.','MarkerSize',12)
plot(Coord_susp1a(1,:),Coord_susp1a(2,:),'r.','MarkerSize',12)
plot(Coord_susp2a(1,:),Coord_susp2a(2,:),'g.','MarkerSize',12)
plot(Coord_susp3a(1,:),Coord_susp3a(2,:),'m.','MarkerSize',12)
hold off



% dlmwrite('Coord_RF1.txt', Coord_RF1, 'delimiter','\t','newline','pc')
% 
% dlmwrite('Coord_susp1a.txt', Coord_susp1a, 'delimiter','\t','newline','pc')
% dlmwrite('Coord_susp2a.txt', Coord_susp2a, 'delimiter','\t','newline','pc')
% dlmwrite('Coord_susp3a.txt', Coord_susp3a, 'delimiter','\t','newline','pc')