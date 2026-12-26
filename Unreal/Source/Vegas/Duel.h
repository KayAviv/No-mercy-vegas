#pragma once

// Deterministic melee timing. Distance is sampled at impact, not at wind-up.
// Pass current button states each frame. Holding a strike repeats after recovery.
struct FVegasDuel
{
    float Health = 100.f, EnemyHealth = 100.f;
    bool Active = false;
    float PunchPose = 0.f, KickPose = 0.f, GuardPose = 0.f;
    float EnemyPunchPose = 0.f, HurtPose = 0.f, EnemyHurtPose = 0.f;

    void Start()
    {
        *this = FVegasDuel{};
        Active = true;
    }

    void Step(float Dt, float DistanceCm, bool Punch, bool Kick, bool Guard)
    {
        if (!Active || !(Dt > 0.f) || !(DistanceCm >= 0.f)) return;
        // Bound the work on resume after suspension, and never skip contact.
        float Remaining = Dt > .5f ? .5f : Dt;
        while (Active && Remaining > 0.f)
        {
            constexpr float MaxStep = 1.f / 120.f;
            const float Delta = Remaining > MaxStep ? MaxStep : Remaining;
            Advance(Delta, DistanceCm, Punch, Kick, Guard);
            Remaining -= Delta;
        }
    }

private:
    enum class EMove { Idle, Jab, Roundhouse };
    EMove Move = EMove::Idle;
    float StrikeTime = 0.f;
    float RivalTime = 0.f;
    float RivalWait = .62f;
    unsigned RivalSequence = 0;
    bool RivalAttacking = false;

    static float Positive(float V) { return V > 0.f ? V : 0.f; }

    static float Envelope(float T, float Contact, float End)
    {
        const float V = T <= Contact ? T / Contact : (End - T) / (End - Contact);
        const float A = Positive(V);
        return A * A * (3.f - 2.f * A);
    }

    void Advance(float Delta, float Distance, bool Punch, bool Kick, bool Guard)
    {
        HurtPose = Positive(HurtPose - Delta * 4.6f);
        EnemyHurtPose = Positive(EnemyHurtPose - Delta * 5.f);
        const bool Blocking = Guard && Move == EMove::Idle;
        GuardPose = Blocking ? 1.f - Positive(1.f - GuardPose - Delta * 14.f)
                             : Positive(GuardPose - Delta * 12.f);

        if (Move == EMove::Idle && !Blocking && HurtPose < .48f && (Punch || Kick))
        {
            Move = Kick ? EMove::Roundhouse : EMove::Jab;
            StrikeTime = 0.f;
        }
        if (Move != EMove::Idle)
        {
            const bool IsKick = Move == EMove::Roundhouse;
            const float Contact = IsKick ? .32f : .145f;
            const float End = IsKick ? .83f : .45f;
            const float Last = StrikeTime;
            StrikeTime += Delta;
            float& Pose = IsKick ? KickPose : PunchPose;
            Pose = Envelope(StrikeTime, Contact, End);
            if (Last < Contact && StrikeTime >= Contact && Distance <= (IsKick ? 230.f : 175.f))
            {
                EnemyHealth = Positive(EnemyHealth - (IsKick ? 26.f : 14.f));
                EnemyHurtPose = 1.f;
                if (EnemyHealth == 0.f)
                {
                    Active = false;
                    EnemyPunchPose = GuardPose = PunchPose = KickPose = 0.f;
                    return;
                }
            }
            if (StrikeTime >= End)
            {
                Pose = 0.f;
                Move = EMove::Idle;
            }
        }

        // The opponent commits to a visible wind-up. Stepping out of reach
        // during that interval avoids the strike, even after it has started.
        if (!RivalAttacking)
        {
            RivalWait = Positive(RivalWait - Delta);
            if (RivalWait > 0.f || Distance > 205.f) return;
            RivalAttacking = true;
            RivalTime = 0.f;
        }
        constexpr float Contact = .38f, End = .71f;
        const float Before = RivalTime;
        RivalTime += Delta;
        EnemyPunchPose = Envelope(RivalTime, Contact, End);
        if (Before < Contact && RivalTime >= Contact && Distance <= 190.f)
        {
            const bool Deflected = Blocking && GuardPose >= .8f;
            if (Deflected)
            {
                HurtPose = .2f;
            }
            else
            {
                Health = Positive(Health - (RivalSequence % 3 == 2 ? 20.f : 13.f));
                HurtPose = 1.f;
                Move = EMove::Idle;
                PunchPose = KickPose = 0.f;
                if (Health == 0.f)
                {
                    Active = false;
                    EnemyPunchPose = GuardPose = 0.f;
                    return;
                }
            }
        }
        if (RivalTime >= End)
        {
            RivalAttacking = false;
            EnemyPunchPose = 0.f;
            ++RivalSequence;
            RivalWait = RivalSequence % 3 == 1 ? .23f : .58f;
        }
    }
};
