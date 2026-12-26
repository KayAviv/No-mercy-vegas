#include "VegasHUD.h"
#include "Engine/Canvas.h"
#include "Engine/Engine.h"
#include "Engine/Font.h"
#include "GameFramework/PlayerController.h"
#include "InputCoreTypes.h"

void AVegasHUD::DrawHUD()
{
    Super::DrawHUD();
    Punch = Kick = Guard = false;
    MoveX = MoveY = Turn = 0.f;
    APlayerController* PC = GetOwningPlayerController();
    if (!Canvas || !PC || Canvas->SizeX < 1 || Canvas->SizeY < 1)
        return;

    // Fixed logical dimensions keep the same touch targets on ultrawide screens.
    const float S = FMath::Min(Canvas->SizeX / 1280.f, Canvas->SizeY / 720.f);
    const float W = Canvas->SizeX / S;
    const float H = Canvas->SizeY / S;
    const float Margin = FMath::Max(42.f, W * .043f);
    const float R = W - Margin;
    const FVector2D Stick(Margin + 118.f, H - 152.f);
    const FVector2D Hit(R - 63.f, H - 100.f);
    const FVector2D Foot(R - 151.f, H - 209.f);
    const FVector2D Shield(R - 219.f, H - 85.f);
    const FVector2D Left(R - 249.f, H - 334.f);
    const FVector2D Right(R - 49.f, H - 334.f);
    const FVector2D Use(R - 145.f, H - (Driving ? 134.f : 447.f));
    const bool bInteract = !Prompt.IsEmpty();
    FVector2D Axis = FVector2D::ZeroVector;
    bool bUsing = false;
    for (int32 I = 0; I < 10; ++I)
    {
        float X = 0.f, Y = 0.f;
        bool Down = false;
        PC->GetInputTouchState(static_cast<ETouchIndex::Type>(I), X, Y, Down);
        FContact& F = Fingers[I];
        if (!Down)
        {
            F = FContact();
            continue;
        }
        const FVector2D P(X / S, Y / S);
        auto Near = [&P](const FVector2D& Center, float Radius)
        {
            return (P - Center).SizeSquared() <= Radius * Radius;
        };
        if (!F.Down)
        {
            F.Down = true;
            F.Start = P;
            if (Near(Stick, 145.f))
                F.Pad = EPad::Stick;
            else if (bInteract && FMath::Abs(P.X - Use.X) < 151 && FMath::Abs(P.Y - Use.Y) < 46)
            {
                F.Pad = EPad::Action;
                bPendingAction = true;
            }
            else if (!Driving && Near(Hit, 77.f)) F.Pad = EPad::Punch;
            else if (!Driving && Near(Foot, 67.f)) F.Pad = EPad::Kick;
            else if (!Driving && Near(Shield, 67.f)) F.Pad = EPad::Guard;
            else if (Near(Left, 60.f)) F.Pad = EPad::Left;
            else if (Near(Right, 60.f)) F.Pad = EPad::Right;
            else if (P.X > W * .43f) F.Pad = EPad::Look;
        }
        switch (F.Pad)
        {
        case EPad::Stick:
            Axis = (P - Stick) / 91.;
            if (Axis.SizeSquared() > 1.) Axis.Normalize();
            if (Axis.SizeSquared() < .013) Axis = FVector2D::ZeroVector;
            break;
        case EPad::Look:
            Turn = FMath::Clamp(static_cast<float>(P.X - F.Start.X) / 108.f, -1.f, 1.f);
            break;
        case EPad::Left: Turn = -1.f; break;
        case EPad::Right: Turn = 1.f; break;
        case EPad::Punch: Punch = !Driving; break;
        case EPad::Kick: Kick = !Driving; break;
        case EPad::Guard: Guard = !Driving; break;
        case EPad::Action: bUsing = true; break;
        default: break;
        }
    }
    MoveX = -Axis.Y;
    MoveY = Axis.X;
    if (Driving && FMath::IsNearlyZero(Turn)) Turn = MoveY;

    const FLinearColor Ink(.006f,.011f,.026f,.83f);
    const FLinearColor Mint(.14f,1.f,.73f,1.f);
    const FLinearColor Rose(1.f,.096f,.19f,1.f);
    const FLinearColor Amber(1.f,.65f,.12f,1.f);
    const FLinearColor Steel(.39f,.53f,.69f,.62f);
    const FLinearColor White(.94f,.97f,1.f,1.f);
    auto Box = [&](float X, float Y, float A, float B, FLinearColor C)
    {
        DrawRect(C, X*S, Y*S, A*S, B*S);
    };
    auto Line = [&](FVector2D A, FVector2D B, FLinearColor C, float Thickness)
    {
        DrawLine(A.X*S,A.Y*S,B.X*S,B.Y*S,C,Thickness*S);
    };
    auto Ring = [&](FVector2D O, float Radius, FLinearColor Color, float Thickness, int32 N)
    {
        FVector2D A = O + FVector2D(Radius,0);
        for (int32 I=1; I<=N; ++I)
        {
            const float T = (2.f*PI*I)/N;
            const FVector2D B = O + FVector2D(FMath::Cos(T),FMath::Sin(T))*Radius;
            Line(A,B,Color,Thickness);
            A=B;
        }
    };
    auto Text = [&](const FString& Str, FVector2D Center, float Height, float Width, FLinearColor Color)
    {
        UFont* Font = GEngine ? GEngine->GetMediumFont() : nullptr;
        float A=0.f,B=0.f;
        GetTextSize(Str,A,B,Font,1.f);
        if (A <= 0 || B <= 0) return;
        const float K = S * FMath::Min(Height / B,Width / A);
        const float X = Center.X*S-A*K*.5f;
        const float Y = Center.Y*S-B*K*.5f;
        DrawText(Str, FLinearColor::Black,X+S,Y+S,Font,K,false);
        DrawText(Str,Color,X,Y,Font,K,false);
    };

    // Heading-up radar. Relative +X is forward, +Y is the player's right.
    const FVector2D Radar(Margin+91.f,122.f);
    Ring(Radar,44.f,Ink,88.f,36);
    Ring(Radar,88.f,Steel,2.f,44);
    Ring(Radar,46.f,Steel,1.f,32);
    Line(Radar-FVector2D(79,0),Radar+FVector2D(79,0),Steel,1.f);
    Line(Radar-FVector2D(0,79),Radar+FVector2D(0,79),Steel,1.f);
    Line(Radar-FVector2D(9,85),Radar+FVector2D(9,-85),Mint,4.f);
    FVector2D Aim(RadarTarget.Y,-RadarTarget.X);
    if (Aim.SizeSquared()>1.) Aim.Normalize();
    if (Aim.SizeSquared()>.00001)
    {
        const FVector2D Pin = Radar+Aim*76.;
        Ring(Pin,4.f,Fighting?Rose:Amber,8.f,12);
    }
    Line(Radar+FVector2D(-8,8), Radar+FVector2D(0,-10),Mint,4.f);
    Line(Radar+FVector2D(8,8), Radar+FVector2D(0,-10),Mint,4.f);

    auto Vital = [&](float X, const FString& Title, float Hp, FLinearColor Color)
    {
        Box(X,39,248,68,Ink);
        Text(Title,FVector2D(X+124,61),22,218,White);
        Box(X+14,83,220,8,Steel);
        Box(X+14,83,220*FMath::Clamp(Hp*.01f,0.f,1.f),8,Color);
    };
    Vital(Margin+201,Driving?TEXT("DRIVER"):TEXT("PLAYER"),Health,Mint);
    if (Fighting) Vital(R-248,TEXT("RIVAL"),EnemyHealth,Rose);
    if (!Notice.IsEmpty())
    {
        Box(W*.5f-262,134,524,50,Ink);
        Text(Notice,FVector2D(W*.5f,159),23,498,White);
    }
    Ring(Stick,51,Ink,100,36);
    Ring(Stick,103,Steel,2,40);
    Ring(Stick+Axis*70.,18,Mint,32,18);
    Text(Driving?TEXT("DRIVE"):TEXT("MOVE"),Stick-FVector2D(0,125),20,150,White);

    auto Button = [&](FVector2D P, float Radius, const FString& Name, bool Held)
    {
        Ring(P,Radius*.5f,Ink,Radius,24);
        Ring(P,Radius,Held?Mint:Steel,Held?5.f:2.f,32);
        Text(Name,P,22,Radius*1.68f,Held?Mint:White);
    };
    Button(Left,43,TEXT("<"),Turn<-.1f);
    Button(Right,43,TEXT(">"),Turn>.1f);
    Text(Driving?TEXT("STEER"):TEXT("TURN"),(Left+Right)*.5,17,90,White);
    if (!Driving)
    {
        Button(Hit,62,TEXT("PUNCH"),Punch);
        Button(Foot,53,TEXT("KICK"),Kick);
        Button(Shield,54,TEXT("GUARD"),Guard);
    }
    if (bInteract)
    {
        Box(Use.X-144,Use.Y-35,288,70,Ink);
        Box(Use.X-144,Use.Y-35,bUsing?12:5,70,Mint);
        Text(Prompt,Use,23,251,Mint);
    }
}
