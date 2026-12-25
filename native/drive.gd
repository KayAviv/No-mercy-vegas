extends RefCounted
var index=0
var x=3.0
var z=45.0
var a=0.0
var vx=0.0
var vz=0.0
var speed=0.0
var score=0.0
var slip=0.0
var steer=0.0
var yaw=0.0
var time=0.0
var cool=0.0
var traffic=[]
func _init(car_index=0):
	index=car_index&3
	for lane in range(-3,4):
		for d in range(4):
			var dir=1 if d<2 else -1
			var axis=d%2==1
			var path=lane*100+dir*(-3 if axis else 3)
			var angle=dir*PI/2 if axis else (0.0 if dir>0 else PI)
			for n in range(2):
				var r=((lane+3)*27+d*47+n*310+103)%620-310
				if lane==0 and not axis and abs(r-45)<30:
					r-=85
				traffic.append({"x":float(r if axis else path),"z":float(path if axis else r),"a":angle,"index":(lane+d+n+4)%4,"v":11+(lane+3)%3,"axis":axis,"dir":dir})

func _push(nx,nz,depth,tx=0.,tz=0.):
	x+=nx*depth
	z+=nz*depth
	var dot=(vx-tx)*nx+(vz-tz)*nz
	if dot<0:
		vx-=1.19*dot*nx
		vz-=1.19*dot*nz
	if dot< -2:
		cool=.7
		yaw*=.48

func step(dt,k):
	time+=dt
	cool=max(0.,cool-dt)
	var up=int(k.get("up",false))
	var down=int(k.get("down",false))
	var f=vx*sin(a)-vz*cos(a)
	var l=vx*cos(a)+vz*sin(a)
	steer+=(int(k.get("right",false))-int(k.get("left",false))-steer)*(1.-exp(-10.*dt))
	var drifting=k.get("drift",false) and f>6.
	var torque=[14.,12.8,15.4,13.7][index]
	if up!=0 or down!=0:
		f+=(up*(24. if f<0 else torque)-down*(24. if f>0 else 8.))*dt
	else:
		f-=clamp(f,-2.,2.)*.76*dt
	f=clamp(f*exp(-dt*(.021+.0048*abs(f)+(.23 if drifting else 0.))),-13.,48.)
	var target=steer*clamp(f/7.,-1.,1.)*(2.05 if drifting else 1.83/(1.+abs(f)*.019))
	yaw+=(target-yaw)*(1.-exp(-dt*9.))
	var da=yaw*dt
	a+=da
	var local=l*cos(da)-f*sin(da)
	f=f*cos(da)+l*sin(da)
	l=local*exp(-dt*(2.4 if drifting else 13.))
	vx=f*sin(a)+l*cos(a)
	vz=-f*cos(a)+l*sin(a)
	x+=vx*dt
	z+=vz*dt
	var sx=sin(a)
	var sz=-cos(a)
	for t in traffic:
		var v=t.dir*t.v
		var axis="x" if t.axis else "z"
		t[axis]+=dt*(v if t.axis else -v)
		if t[axis]>310.:
			t[axis]-=620.
		if t[axis]<-310.:
			t[axis]+=620.
		if abs(t.x-x)>5 or abs(t.z-z)>5:
			continue
		for i in range(-1,2):
			for j in range(-1,2):
				var dx=x+sx*i*1.23-t.x-(1.23*j if t.axis else 0.)
				var dz=z+sz*i*1.23-t.z-(0. if t.axis else 1.23*j)
				var dist=sqrt(dx*dx+dz*dz)
				if dist<2.08 and dist>.000001:
					_push(dx/dist,dz/dist,2.08-dist,v if t.axis else 0.,0. if t.axis else -v)
	for iteration in range(2):
		for i in range(-1,2):
			var px=x+sx*i*1.25
			var pz=z+sz*i*1.25
			if abs(px)>309.9:
				_push(-sign(px),0.,abs(px)-309.9)
			if abs(pz)>309.9:
				_push(0.,-sign(pz),abs(pz)-309.9)
			var dx=px-(floor(px/100.)*100.+50.)
			var dz=pz-(floor(pz/100.)*100.+50.)
			if abs(dx)<40.06 and abs(dz)<40.06:
				if abs(dx)>abs(dz):
					_push(sign(dx),0.,40.06-abs(dx))
				else:
					_push(0.,sign(dz) if dz!=0. else 1.,40.06-abs(dz))
	speed=vx*sx+vz*sz
	slip=atan2(abs(-vx*sz+vz*sx),max(.1,abs(speed)))
	if cool<=0. and slip>.155 and speed>7.:
		score+=dt*speed*slip*12.
