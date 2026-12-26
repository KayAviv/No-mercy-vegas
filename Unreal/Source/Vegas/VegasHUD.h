#pragma once

#include "CoreMinimal.h"
#include "GameFramework/HUD.h"
#include "VegasHUD.generated.h"

UCLASS()
class VEGAS_API AVegasHUD : public AHUD
{
    GENERATED_BODY()

public:
    virtual void DrawHUD() override;

    float MoveX = 0.f;
    float MoveY = 0.f;
    float Turn = 0.f;
    float Health = 100.f;
    float EnemyHealth = 100.f;
    bool Punch = false;
    bool Kick = false;
    bool Guard = false;
    bool Driving = false;
    bool Fighting = false;
    FString Prompt;
    FString Notice;
    FVector2D RadarTarget = FVector2D::ZeroVector;

    bool ConsumeAction()
    {
        const bool bRequested = bPendingAction;
        bPendingAction = false;
        return bRequested;
    }

private:
    enum class EPad : uint8 { None, Stick, Look, Left, Right, Punch, Kick, Guard, Action };
    struct FContact
    {
        EPad Pad = EPad::None;
        FVector2D Start = FVector2D::ZeroVector;
        bool Down = false;
    };
    FContact Fingers[10];
    bool bPendingAction = false;
};
