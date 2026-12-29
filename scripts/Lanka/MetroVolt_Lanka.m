function MetroVolt_Lanka(action)
% Run from scripts. 'film' runs one 60 s model copy and exports the movie.
if nargin==0, action='preview'; end
root=fileparts(mfilename('fullpath')); cd(root);
D=load('LankaRoute.mat');
record='LankaDrive.mat';
switch lower(action)
    case {'preview','demo'}
        t=(0:1/30:60)'; s=8*t+10*(1-cos(t/5)); v=8+2*sin(t/5);
        f=interp1(D.route(:,1),D.route(:,6),s+3);
        r=interp1(D.route(:,1),D.route(:,6),s-3);
        A=[t s v .65*(f+r)/2 f r nan(size(s)) v*600/pi];
        tag='ILLUSTRATIVE PREVIEW';
    case {'film','run'}
        project=root;
        if ~isfile(fullfile(root,'MetroVolt_3D_Road.slx')), project=fileparts(root); end
        A=drive(project,60,root);
        cd(root);
        if isfile(record)
            copyfile(record,['Lanka_Backup_' datestr(now,'yyyymmdd_HHMMSS_FFF') '.mat']);
        end
        save(record,'A');
        tag='SIMULINK REPLAY';
    case {'replay','export'}
        if isfile(record)
            S=load(record,'A'); A=S.A; tag='SIMULINK REPLAY';
        else
            error('Run MetroVolt_Lanka(''film'') to make a recording first.');
        end
    otherwise
        error('Use preview, demo, film, run, replay or export.');
end
cinema(D,A,tag,any(strcmpi(action,{'film','export','demo'})));
end
function data=drive(root,duration,assets)
back=onCleanup(@() cd(assets)); %#ok<NASGU>
cd(root);
evalin('base','setup_bus_parameters');
u=load(fullfile(root,'..','models','UrbanDrivingCycle.mat'),'urbanCycle');
assignin('base','urbanCycle',u.urbanCycle);
src='MetroVolt_3D_Road';
file=fullfile(root,[src '.slx']);
assert(isfile(file),'Extract the package directly into scripts beside MetroVolt_3D_Road.slx.');
if bdIsLoaded(src), assert(strcmp(get_param(src,'Dirty'),'off'),'Save the source first.'); end
mdl='MetroVolt_Lanka_Run'; k=1;
while bdIsLoaded(mdl)||isfile([mdl '.slx'])
    k=k+1; mdl=sprintf('MetroVolt_Lanka_Run_%d',k);
end
copyfile(file,[mdl '.slx']); load_system(mdl);
rt=sfroot;
pulses=fileread(fullfile(assets,'bumps.txt'));
for j=1:2
    sides={'Front','Rear'}; path=[mdl '/' sides{j} ' Road Profile'];
    ch=rt.find('-isa','Stateflow.EMChart','Path',path);
    assert(numel(ch)==1,'Cannot locate %s',path);
    ch.Script=sprintf(['function [z,vz]=roadProfile(x,v)\n' ...
    's=x+(%d); z=0; vz=0;\nP=[\n%s];\n' ...
    'for k=1:size(P,1)\n a=(s-P(k,1))/P(k,2);\n' ...
    'if a>0 && a<1\n z=z+P(k,3)*sin(pi*a)^2;\n' ...
    'vz=vz+v*P(k,3)*pi/P(k,2)*sin(2*pi*a);\nend\nend\nend\n'],9-6*j,pulses);
end
% Log the exact signals driving the model and front/rear contact blocks.
names={'Front Road Profile','Front Road Profile','FL Tyre Contact Model','RL Tyre Contact Model2','FL Suspension Travel','MetroVolt Instruments','MetroVolt Instruments'};
ports=[1 2 1 1 1 3 2];
for j=1:7
    h=get_param([mdl '/' names{j}],'PortHandles');
    ln=get_param(h.Inport(ports(j)),'Line'); origin=get_param(ln,'SrcPortHandle');
    out=add_block('simulink/Sinks/To Workspace',[mdl '/Route log ' num2str(j)],...
      'VariableName',sprintf('mvLog%d',j),'SaveFormat','Timeseries','Position',[50 2600+70*j 190 2630+70*j]);
    q=get_param(out,'PortHandles'); add_line(mdl,origin,q.Inport(1),'autorouting','on');
end
set_param(mdl,'StopTime',num2str(duration),'SimulationCommand','update');
save_system(mdl);
fprintf('Running %s. The curved view opens after simulation.\n',mdl);
out=sim(mdl,'ReturnWorkspaceOutputs','on');
for j=1:7
    a=out.get(sprintf('mvLog%d',j));
    [t,ix]=unique(a.Time(:),'last'); vals=double(a.Data(:));
    if j==1, grid=linspace(t(1),t(end),ceil(t(end)*30)+1)'; end
    sig(:,j)=interp1(t,vals(ix),grid,'linear','extrap'); %#ok<AGROW>
end
f=sig(:,3)-sig(1,3); r=sig(:,4)-sig(1,4);
% FL scope receives suspension displacement in mm (wheel relative to body).
heave=f-(sig(:,5)-sig(1,5))/1000;
if max(abs(heave))>.45, error('Check wheel height and FL travel units. Expected m and mm.'); end
data=[grid sig(:,1:2) heave f r sig(:,6:7)];
end
function cinema(D,A,tag,write)
fps=30; duration=min(60,A(end,1)); N=round(duration*fps);
assert(N>1 && all(diff(A(:,1))>0),'Check timestamps.');
t=(0:N-1)'/fps;
A=interp1(A(:,1),A,t,'linear','extrap');
s=A(:,2);
assert(all(isfinite(s)) && min(s)>-55 && max(s)<2060,'Drive outside scene bounds.');
R=interp1(D.route(:,1),D.route(:,2:8),s);
F=interp1(D.route(:,1),D.route(:,2:3),s+3);
B=interp1(D.route(:,1),D.route(:,2:3),s-3);
pos=(F+B)/2; yaw=atan2(F(:,2)-B(:,2),F(:,1)-B(:,1));
m=min(N,round(27.5*fps)+1);
fixed=[pos(m,1)+8.8*sin(yaw(m)) pos(m,2)-8.8*cos(yaw(m)) R(m,6)+4.2];
scr=get(0,'ScreenSize'); scale=max(1,min([80 floor((scr(3)-60)/16) floor((scr(4)-140)/9)]));
fig=figure('Name','MetroVolt | Sri Lanka','NumberTitle','off','Color',[.72 .85 .92],...
 'Units','pixels','MenuBar','none','ToolBar','none','Resize','off','Position',[20 60 16*scale 9*scale],'Renderer','opengl');
ax=axes('Parent',fig,'Position',[0 0 1 1]); hold(ax,'on');
axis(ax,'equal'); axis(ax,'off');
xlim(ax,[-100 2200]); ylim(ax,[-600 600]); zlim(ax,[-60 150]);
set(ax,'Projection','perspective','CameraViewAngle',35,'CameraUpVector',[0 0 1]);
drawPart(ax,D,'land');
% Reuse a moving pool of models in the opposite lane.
traffic=gobjects(24,1);
for q=1:24
    traffic(q)=hgtransform('Parent',ax);
    drawPart(traffic(q),D,sprintf('car%d',mod(q-1,8)));
end
% Additional pedestrians stay on the near footpath.
walkers=gobjects(10,1); boots=gobjects(10,2);
for q=1:10
    walkers(q)=hgtransform('Parent',ax);
    drawPart(walkers(q),D,sprintf('person%d',mod(q,3)));
    for r=1:2
        boots(q,r)=hgtransform('Parent',walkers(q));
        drawPart(boots(q,r),D,'leg');
    end
end
body=hgtransform('Parent',ax); drawPart(body,D,'body');
w=gobjects(4,1);
for j=1:4, w(j)=hgtransform('Parent',ax); drawPart(w(j),D,'wheel'); end
light('Parent',ax,'Position',[-.4 -.5 1],'Style','infinite');
banner(fig,.924,['   METROVOLT     /     SRI LANKA   /   HILL COUNTRY             ' tag],scale);
hud=banner(fig,0,'',scale);
shots={'FRONT','SIDE TRACK','CHASE','AERIAL','FRONT WHEEL','ROADSIDE','LOW REAR','OVERHEAD','ORBIT','WIDE'};
if write
    file=fullfile(pwd,['Lanka_' datestr(now,'yyyymmdd_HHMMSS') '.mp4']);
    writer=VideoWriter(file,'MPEG-4'); writer.FrameRate=fps; writer.Quality=95; open(writer);
    closer=onCleanup(@() close(writer));
    old=[]; prev=[]; last=0; change=0;
end
i=1; timer0=tic;
while isgraphics(fig)
    base=makehgtform('translate',[pos(i,:) R(i,6)])*makehgtform('zrotate',yaw(i))*makehgtform('yrotate',-atan(R(i,7)));
    pool=(0:23)';
    num=pool+24*round(((s(i)+8*t(i))/13-pool)/24);
    station=13*num+4*sin(7.5*num)-8*t(i);
    walkersAt=(0:9)'*22+1.12*t(i)+7;
    walkersAt=walkersAt+220*round((s(i)-walkersAt)/220);
    path=interp1(D.route(:,1),D.route(:,2:8),[station;walkersAt],'linear','extrap');
    for q=1:24
        a=path(q,3);
        xyz=[path(q,1)+4*sin(a) path(q,2)-4*cos(a) path(q,6)+path(q,5)];
        set(traffic(q),'Matrix',makehgtform('translate',xyz)*makehgtform('zrotate',a+pi)*makehgtform('yrotate',atan(path(q,7))));
    end
    for q=1:10
        vrow=path(q+24,:); a=vrow(3);
        xyz=[vrow(1)-2.13*sin(a) vrow(2)+2.13*cos(a) vrow(6)+.05];
        set(walkers(q),'Matrix',makehgtform('translate',xyz)*makehgtform('zrotate',a));
        for r=1:2
            phase=(-1)^r;
            set(boots(q,r),'Matrix',makehgtform('translate',[0 .1*phase .8])*makehgtform('yrotate',.38*phase*sin(6*t(i)+q)));
        end
    end
    set(body,'Matrix',base*makehgtform('translate',[0 0 A(i,4)]));
    for j=1:4
        side=1.1*(-1)^(j+1); front=j<3;
        delta=front*atan2(6*R(i,4),1-side*R(i,4));
        set(w(j),'Matrix',base*makehgtform('translate',[6*front-3 side .5+A(i,6-front)])*...
            makehgtform('zrotate',delta)*makehgtform('yrotate',s(i)/.5));
    end
    [eyeP,aim,up,fov,id]=shot(t(i),base,fixed);
    set(ax,'CameraPosition',eyeP,'CameraTarget',aim,'CameraUpVector',up,'CameraViewAngle',fov);
    soc='--'; if isfinite(A(i,7)), soc=sprintf('%.2f%%',A(i,7)); end
    set(hud,'String',sprintf('   %02d   %s       |       %.1f km/h       %.0f rpm       SOC %s       %.1f m    Grade %+.1f%%    %.1f s',id,shots{id},3.6*A(i,3),A(i,8),soc,s(i),100*R(i,7),t(i)));
    drawnow;
    if ~isgraphics(fig), break; end
    if write
        cap=getframe(fig); img=cap.cdata;
        img=img(1:2*floor(end/2),1:2*floor(end/2),:);
        if id~=last, old=prev; change=i; last=id; end
        prev=img;
        if ~isempty(old) && i-change<10
            f=(i-change+1)/11; f=f*f*(3-2*f);
            img=uint8((1-f)*single(old)+f*single(img));
        end
        writeVideo(writer,img);
        if mod(i,150)==0, fprintf('Rendered %d / %d frames\n',i,N); end
        i=i+1;
    else
        if i==1, timer0=tic; end
        pause(max(0,i/fps-toc(timer0)));
        i=max(i+1,1+floor(toc(timer0)*fps));
    end
    if i>N, break; end
end
if write
    clear closer
    if i<=N, warning('Partial export. Window was closed.'); end
    fprintf('Video: %s\n',file);
end
end
function h=banner(fig,y,msg,scale)
h=annotation(fig,'textbox',[0 y 1 .076],'String',msg,'Interpreter','none',...
 'Color',[.43 .97 .88],'BackgroundColor',[.04 .105 .16],'EdgeColor','none',...
 'FontSize',max(7,scale*.16),'FontWeight','bold','VerticalAlignment','middle','FitBoxToText','off');
end
function [E,A,U,f,id]=shot(t,M,fixed)
id=floor(t/5)+1; u=mod(t,5)/5; u=u*u*(3-2*u);
a=[0 0 1.55]; U=[0 0 1]; f=34;
switch id
    case 1, e=[16-4*u -7 9-2*u];
    case 2, e=[6-11*u -9 5.3]; f=48;
    case 3, e=[-16 -3+3*u 6];
    case 4, e=[-15 -12 26+8*u]; a=[6 0 0]; f=44;
    case 5, e=[4.35-1.7*u 2.5 .76]; a=[3 1 .74]; f=70;
    case 6, e=[0 -9.5 2.2]; f=46;
    case 7, e=[-13 -1.7 1.55+u];
    case 8, e=[0 0 29]; U=M(1:3,1)'; a=[0 0 0]; f=44;
    case {9,10}
        id=9; theta=2*pi*(t-40)/10; e=[-12*cos(theta) -12*sin(theta) 21];
    otherwise
        id=10; u=(t-50)/10; e=[-18-26*u -8-8*u 11+6*u]; a=[10 0 3]; f=35;
end
E=(M(1:3,:)*[e 1]')'; A=(M(1:3,:)*[a 1]')';
if id==6, E=fixed; end
end
function drawPart(parent,D,key)
patch('Parent',parent,'Faces',D.([key 'F']),'Vertices',D.([key 'V']),...
 'FaceVertexCData',D.([key 'C']),'FaceColor','flat','EdgeColor','none',...
 'FaceLighting','flat','AmbientStrength',.69,'DiffuseStrength',.48,'SpecularStrength',.04);
end
