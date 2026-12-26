#include "Strip.h"
#include "Components/SkyAtmosphereComponent.h"
#include "CoreMinimal.h"
#include "Engine/World.h"
#include "Engine/StaticMesh.h"
#include "GameFramework/Actor.h"
#include "Components/InstancedStaticMeshComponent.h"
#include "Components/PointLightComponent.h"
#include "Components/DirectionalLightComponent.h"
#include "Components/SkyLightComponent.h"
#include "Components/TextRenderComponent.h"
#include "Components/ExponentialHeightFogComponent.h"
#include "Materials/MaterialInstanceDynamic.h"

namespace
{
struct FStripSet
{
    AActor* Owner;
    USceneComponent* Root;
    UStaticMesh* Meshes[3];
    UMaterialInterface* Base;
    TMap<uint64,UInstancedStaticMeshComponent*> Batches;
    FRandomStream Rand{437612};
    explicit FStripSet(AActor* InOwner):Owner(InOwner)
    {
        Root=NewObject<USceneComponent>(Owner);
        Root->SetMobility(EComponentMobility::Static);
        Owner->SetRootComponent(Root);
        Root->RegisterComponent();
        Meshes[0]=LoadObject<UStaticMesh>(nullptr,TEXT("/Engine/BasicShapes/Cube.Cube"));
        Meshes[1]=LoadObject<UStaticMesh>(nullptr,TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));
        Meshes[2]=LoadObject<UStaticMesh>(nullptr,TEXT("/Engine/BasicShapes/Sphere.Sphere"));
        Base=LoadObject<UMaterialInterface>(nullptr,TEXT("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial"));
    }
    static FColor C(uint32 RGB){ return FColor((RGB>>16)&255,(RGB>>8)&255,RGB&255); }
    template<class T> T* Part(const FVector& P,const FRotator& R=FRotator::ZeroRotator)
    {
        T* V=NewObject<T>(Owner);
        V->SetupAttachment(Root);
        V->SetMobility(EComponentMobility::Movable);
        V->SetRelativeLocationAndRotation(P,R);
        return V;
    }
    void Shape(FVector P,FVector D,uint32 Color,bool Block=false,int Form=0,FRotator Rot=FRotator::ZeroRotator)
    {
        if(!Meshes[Form])return;
        const uint64 Key=Color|(uint64(Form)<<32)|(uint64(Block)<<36);
        UInstancedStaticMeshComponent*& M=Batches.FindOrAdd(Key);
        if(!M)
        {
            M=NewObject<UInstancedStaticMeshComponent>(Owner);
            M->SetupAttachment(Root);
            M->SetMobility(EComponentMobility::Static);
            M->SetStaticMesh(Meshes[Form]);
            M->SetCollisionProfileName(Block?FName(TEXT("BlockAll")):FName(TEXT("NoCollision")));
            M->SetGenerateOverlapEvents(false);
            M->SetCastShadow(Block);
            if(Base)
            {
                auto* Mat=UMaterialInstanceDynamic::Create(Base,M);
                Mat->SetVectorParameterValue(TEXT("Color"),FLinearColor::FromSRGBColor(C(Color)));
                M->SetMaterial(0,Mat);
            }
            M->RegisterComponent();
        }
        M->AddInstance(FTransform(Rot,P,D/100.0));
    }
    void Lamp(FVector P,uint32 Color,float Strength,float Reach)
    {
        auto* L=Part<UPointLightComponent>(P);
        L->SetCastShadows(false);
        L->SetLightColor(FLinearColor::FromSRGBColor(C(Color)));
        L->SetIntensity(Strength);
        L->SetAttenuationRadius(Reach);
        L->SetSourceRadius(22);
        L->RegisterComponent();
    }
    void Type(FVector P,int S,const TCHAR* Words,float Height,uint32 Color)
    {
        auto* T=Part<UTextRenderComponent>(P,FRotator(0,-90*S,0));
        T->SetText(FText::FromString(Words));
        T->SetHorizontalAlignment(EHTA_Center);
        T->SetVerticalAlignment(EVRTA_TextCenter);
        T->SetWorldSize(Height);
        T->SetTextRenderColor(C(Color));
        T->SetCastShadow(false);
        T->RegisterComponent();
    }
    void Palm(double X,double Y)
    {
        const double H=Rand.FRandRange(640.f,980.f);
        Shape({X,Y,32},{159,159,64},0x57484f,true,1);
        Shape({X,Y,64},{168,168,12},0xe0ac57,false,1);
        Shape({X,Y,H*.5},{36,36,H},0x704333,true,1);
        for(int J=1;J<13;J++)Shape({X,Y,J*H/13},{39,39,10},0xb07b55,false,1);
        for(int J=0;J<13;J++)
        {
            const double A=J*137.51;
            const FVector Axis=FRotator(0,A,0).Vector();
            const double Rise=J%3*28;
            Shape(FVector(X,Y,H+Rise)+Axis*84,{202,54,21},0x307756,false,2,FRotator(16,A,0));
            Shape(FVector(X,Y,H+Rise-4)+Axis*205,{155,46,14},0x23513f,false,2,FRotator(-29,A,0));
        }
    }
    void Resort(double X,int S,int Id)
    {
        constexpr uint32 Gold=0xffc466, Cream=0xffedbb, Wall=0x221d30;
        const uint32 Neon=S>0?0x42dfff:0xff3486;
        const double H=Rand.FRandRange(3600.f,7900.f);
        auto Q=[&](double U,double V,double Z,double W,double D,double T,uint32 K,bool B=false)
        {Shape({X+U,S*V,Z},{W,D,T},K,B);};
        Q(0,3050,613,4260,2300,1226,Wall,true);
        Q(0,3770,H*.5,3730,2170,H,0x151e31,true);
        for(int J=-8;J<=8;J++)
        {
            Q(J*214,2678,(H+1226)*.5,9,18,H-1226,0x80635a);
            for(int R=0;R<int((H-1320)/280);R++)
            {
                const uint32 K=Rand.FRand()<.38f?0x344566:(Rand.FRand()<.6f?Cream:0xd79455);
                Q(J*214+88,2670,1400+R*280,146,26,162,K);
            }
        }
        for(int J=0;J<3;J++)Q(0,3770,H+J*62,3780-J*100,2220-J*100,34,J==1?Neon:Gold);
        for(int J=-10;J<=10;J++)
        {
            Q(J*201,1880,247,184,54,452,0x234159,true);
            Q(J*201+94,1845,242,11,18,463,Gold);
            Q(J*201,1850,449,184,17,18,Cream);
            Q(J*201,1870,866,31,64,646,0x644961);
            Q(J*201,1835,856,10,12,591,J%2?Gold:Neon);
        }
        for(double Z:{500.,541.,1160.,1204.})Q(0,1850,Z,4260,110,16,Gold);
        Q(0,1604,488,1870,670,109,Wall,true);
        for(int J=0;J<3;J++)Q(0,1261,445+J*42,1880,18,11,J==1?Neon:Gold);
        for(int J=-22;J<=22;J++)
        {
            Q(J*41,1249,509,12,14,12,Cream);
            Q(J*41,1410,427,14,14,14,Cream);
        }
        Q(0,1730,738,1840,160,372,0x121022);
        Q(0,1644,908,1844,22,12,Neon);
        Q(0,1644,567,1844,22,12,Neon);
        const TCHAR* Sign=Id==0?(S>0?TEXT("E C L I P S E"):TEXT("A U R E A")):(Id%2?TEXT("O A S I S"):TEXT("N O V A"));
        Type({X,S*1631.,775},S,Sign,208,Cream);
        Type({X,S*1631.,614},S,S>0?TEXT("N I G H T C L U B"):TEXT("C A S I N O"),56,Neon);
        Q(0,1530,9,587,705,4,0x922039);
        for(int I:{-1,1})
        {
            Shape({X+I*781,S*1395.,218},{72,72,436},0x794953,true,1);
            for(int J=0;J<5;J++)Q(I*(938+J*42),1710,576,22,101,1180-J*70,Gold);
            for(int J=0;J<5;J++)
            {
                double V=1240+J*133;
                Shape({X+I*310,S*V,55},{10,10,99},Gold,false,1);
                Shape({X+I*310,S*V,108},{19,19,19},Cream,false,2);
                if(J<4)Q(I*310,V+66,85,9,134,9,0xbd1b49);
            }
            Palm(X+I*1510,S*1395);
            Q(I*1720,1500,38,264,102,66,0x44303e,true);
            for(int J=-2;J<=2;J++)Shape({X+I*1720+J*44,S*1500.,96},{81,96,106},0x2d6647,false,2);
            Q(I*1920,1165,303,15,15,597,0x41374b,true);
            Q(I*1920,1075,596,15,201,16,0x41374b);
            Q(I*1920,969,582,54,101,22,Cream);
        }
        if(FMath::Abs(Id)<=1)
        {
            Lamp({X,S*1270.,361},Neon,5400,810);
            Lamp({X,S*1320.,786},Gold,6600,1080);
            Lamp({X-1600,S*1020.,539},Cream,7600,1270);
        }
    }
};
}
void BuildStrip(UWorld* World)
{
    if(!World)return;
    auto* Owner=World->SpawnActor<AActor>();
    if(!Owner)return;
    FStripSet B(Owner);
    B.Shape({0,0,-55},{40000,16000,110},0x282635,true);
    for(int S:{-1,1})
    {
        B.Shape({0,S*1500.,-6},{40000,800,24},0x736977,true);
        B.Shape({0,S*1108.,6},{40000,23,12},0xc4ada1);
        B.Shape({0,S*1029.,1},{40000,11,2},0xe4d3bf);
        B.Shape({0,S*12.,1},{40000,9,2},0xf7b02a);
        for(int I=-33;I<=33;I++)B.Shape({I*590.,S*520.,1},{245,12,2},0xe5dbd0);
        for(int I=-4;I<=4;I++)B.Resort(1130+I*4380,S,I);
    }
    for(int I=-7;I<=7;I++)B.Shape({-882,I*143.,1.5},{305,67,2},0xdbd3c8);
    auto* Sun=B.Part<UDirectionalLightComponent>({0,0,3100},FRotator(-32,44,0));
    Sun->SetLightColor(FLinearColor(.48f,.61f,1.f));
    Sun->SetIntensity(2.3f);
    Sun->SetAtmosphereSunLight(true);
    Sun->RegisterComponent();
    auto* Air=B.Part<USkyAtmosphereComponent>({0,0,0});
    Air->RegisterComponent();
    auto* Sky=B.Part<USkyLightComponent>({0,0,3300});
    Sky->SetIntensity(.64f);
    Sky->RegisterComponent();
    auto* Fog=B.Part<UExponentialHeightFogComponent>({0,0,32});
    Fog->SetFogDensity(.024f);
    Fog->SetFogInscatteringColor(FLinearColor(.038f,.024f,.092f));
    Fog->RegisterComponent();
}
