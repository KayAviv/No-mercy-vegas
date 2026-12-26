#include "../Source/Vegas/Duel.h"
#include <cassert>
#include <cstdio>
#include <limits>

static void run(FVegasDuel& duel, int frames, float distance, bool punch=false,
                bool kick=false, bool guard=false, int fps=60)
{
    for (int i=0; i<frames; ++i)
    {
        duel.Step(1.f/fps, distance, punch, kick, guard);
        const float poses[] = {duel.PunchPose,duel.KickPose,duel.GuardPose,
                               duel.EnemyPunchPose,duel.HurtPose,duel.EnemyHurtPose};
        for (float pose : poses) assert(pose >= 0.f && pose <= 1.f);
        assert(duel.Health >= 0 && duel.EnemyHealth >= 0);
    }
}

int main()
{
    FVegasDuel d;
    run(d,120,100,true);
    assert(!d.Active && d.EnemyHealth==100);
    d.Start();
    d.Step(std::numeric_limits<float>::quiet_NaN(),110,true,false,false);
    d.Step(-.1f,110,true,false,false);
    assert(d.PunchPose==0);
    run(d,1,175,true);
    assert(d.PunchPose>0 && d.EnemyHealth==100);
    run(d,10,175);
    assert(d.EnemyHealth==86 && d.EnemyHurtPose>0);
    run(d,21,175);
    assert(d.EnemyHealth==86 && d.PunchPose==0);
    d.Start();
    run(d,25,210,true);
    assert(d.EnemyHealth==100);
    run(d,45,210,false,true);
    assert(d.EnemyHealth==74);
    d.Start();
    run(d,14,160,false,true);
    assert(d.KickPose>0);
    run(d,24,250);
    assert(d.EnemyHealth==100);
    d.Start();
    run(d,51,160);
    assert(d.EnemyPunchPose>0 && d.Health==100);
    run(d,20,220);
    assert(d.Health==100);
    d.Start();
    run(d,1200,130,true,true,true);
    assert(d.Health==100 && d.EnemyHealth==100 && d.GuardPose==1);
    d.Start();
    run(d,1200,120);
    assert(!d.Active && d.Health==0 && d.EnemyHealth==100);
    run(d,120,120,true);
    assert(d.EnemyHealth==100);
    const int rates[]={20,30,60,90,120,144};
    for (int fps : rates)
    {
        d.Start();
        assert(d.Active && d.Health==100 && d.EnemyHealth==100 && d.HurtPose==0);
        run(d,8*fps,125,true,false,false,fps);
        assert(!d.Active && d.EnemyHealth==0 && d.Health>0);
        d.Start();
        run(d,5*fps,230,false,true,false,fps);
        assert(!d.Active && d.EnemyHealth==0 && d.Health==100);
    }
    std::puts("Duel timing, poses, reach, guard, knockout, restart passed (20-144 fps)");
}
