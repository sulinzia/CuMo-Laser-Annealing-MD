#模型基本设置
units metal
boundary p p p
atom_style atomic
neighbor 2 bin
neigh_modify every 1 delay 0 check yes
timestep 0.001
#建模
lattice bcc 3.147
region box block 0 127 0 64 0 30

#region box block 0 400 0 200 0 xx units box

create_box 2 box
region s1 sphere 75 75 52 25 units box
create_atoms 2 region s1
region s2 sphere 175 75 52 25 units box
create_atoms 2 region s2
region s3 sphere 275 75 52 25 units box
create_atoms 2 region s3
region s4 sphere 125 126 52 25 units box
create_atoms 2 region s4
region s5 sphere 225 126 52 25 units box
create_atoms 2 region s5
region s6 sphere 325 126 52 25 units box
create_atoms 2 region s6


#原子摩尔质量
mass                1 63.54  #Cu
mass                2 89.96  #Mo

#力场参数设置
pair_style          meam
pair_coeff          * * library.meam Cu Mo CuMo.meam Cu Mo


#保存初始模型
write_data mo.data
write_restart restart.mo
