#include "Coupe.h"
#include "GameFramework/Actor.h"
#include "Engine/StaticMesh.h"
#include "Components/StaticMeshComponent.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "ProceduralMeshComponent.h"

namespace VegasCoupe
{
struct FShell
{
    TArray<FVector> Points, Normals;
    TArray<int32> Indices;
    void Quad(FVector A,FVector B,FVector C,FVector D)
    {
        const int32 I=Points.Num();
        const FVector N=FVector::CrossProduct(B-A,C-A).GetSafeNormal();
        Points.Append({A,B,C,D});
        for(int K=0;K<4;++K) Normals.Add(N);
        Indices.Append({I,I+2,I+1,I,I+3,I+2});
    }
    void Bar(FVector P,FVector S, float Tilt=0)
    {
        const FQuat R(FVector::RightVector,Tilt);
        const FVector X=R.RotateVector(FVector(S.X*.5,0,0));
        const FVector Y(0,S.Y*.5,0);
        const FVector Z=R.RotateVector(FVector(0,0,S.Z*.5));
        for(double Sign : {-1.,1.})
        {
            const FVector V=Sign*X, W=Sign*Z;
            Quad(P+V-Y-W,P+V+Y-W,P+V+Y+W,P+V-Y+W);
            Quad(P-X+Sign*Y-W,P-X+Sign*Y+W,P+X+Sign*Y+W,P+X+Sign*Y-W);
            Quad(P-V-Y+W,P+V-Y+W,P+V+Y+W,P-V+Y+W);
        }
    }
    // Axially symmetric tire, rim or exhaust tube. U,V are the disc axes.
    void Disc(FVector P,float Radius,float Depth,bool Pipe=false)
    {
        const FVector U=Pipe?FVector::RightVector:FVector::UpVector;
        const FVector V=Pipe?FVector::UpVector:FVector::ForwardVector;
        const FVector Axis=FVector::CrossProduct(U,V);
        const FVector H=Axis*(Depth*.5);
        auto Point=[&](int I){double A=I*2.*PI/36.; return double(Radius)*(U*FMath::Cos(A)+V*FMath::Sin(A));};
        for(int I=0;I<36;++I)
        {
            const FVector A=Point(I), B=Point(I+1);
            Quad(P+A-H,P+B-H,P+B+H,P+A+H);
            Quad(P+H,P+H+A,P+H+B,P+H);
            Quad(P-H,P-H+B,P-H+A,P-H);
        }
    }
    // Ring ordering starts at the centerline on the roof and travels right.
    struct FSection { double X,W,Low,High,Inset; };
    void Loft(const TArray<FSection>& Rings)
    {
        TArray<FVector> Prev;
        const int32 Base=Points.Num();
        for(const FSection& R:Rings)
        {
            TArray<FVector> Cur;
            const double K=R.Inset;
            const FVector2D Side[]={{0,1},{.5*K,.995},{.88*K,.98},{K,.943},{.48+.52*K,.864},{.97,.745},{1,.615},{.992,.395},{.969,.21},{.958,.09},{.91,.02},{.77,0}};
            for(int I=-11;I<=11;++I)
            {
                const auto& S=Side[FMath::Abs(I)];
                Cur.Add(FVector(R.X,(I<0?-1.:1.)*S.X*R.W,R.Low+(R.High-R.Low)*S.Y));
            }
            if(Prev.Num()) for(int I=0;I<Cur.Num();++I)
            {
                const int J=(I+1)%Cur.Num();
                Quad(Prev[I],Cur[I],Cur[J],Prev[J]);
            }
            if(!Prev.Num() || &R==&Rings.Last())
            {
                const FVector Center(R.X,0,(R.High+R.Low)*.5);
                for(int I=0;I<Cur.Num();++I)
                {
                    const int J=(I+1)%Cur.Num();
                    if(!Prev.Num()) Quad(Center,Cur[I],Cur[J],Center);
                    else Quad(Center,Cur[J],Cur[I],Center);
                }
            }
            Prev=MoveTemp(Cur);
        }
        // Average adjacent face normals across the curved panels only.
        TMap<FVector,FVector> Smooth;
        for(int I=Base;I<Points.Num();++I) Smooth.FindOrAdd(Points[I],FVector::ZeroVector)+=Normals[I];
        for(int I=Base;I<Points.Num();++I) Normals[I]=Smooth.FindChecked(Points[I]).GetSafeNormal();
    }
};
}
void BuildCoupe(AActor* Car)
{
    if(!Car || !Car->GetRootComponent()) return;
    constexpr const TCHAR* MeshPath=TEXT("/Game/VegasArt/Coupe.Coupe");
    if(UStaticMesh* Asset=LoadObject<UStaticMesh>(nullptr,MeshPath,nullptr,LOAD_NoWarn))
    {
        auto* Mesh=NewObject<UStaticMeshComponent>(Car);
        Mesh->SetMobility(EComponentMobility::Movable);
        Mesh->SetupAttachment(Car->GetRootComponent());
        Mesh->SetStaticMesh(Asset);
        Mesh->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        const FBox Bounds=Asset->GetBoundingBox();
        const double Scale=466./FMath::Max(1.,Bounds.GetSize().X);
        Mesh->SetRelativeScale3D(FVector(Scale));
        Mesh->SetRelativeLocation(-Scale*FVector(Bounds.GetCenter().X,Bounds.GetCenter().Y,Bounds.Min.Z));
        Mesh->RegisterComponent();
        return;
    }
    using VegasCoupe::FShell;
    FShell Paint,Glass,Trim,Metal,Tail,Lamp,Tires;
    Paint.Loft({{-231,89,25,91,.88},{-228,97,19,94,.89},{-211,101,17,96,.87},{-179,103,16,96,.81},{-146,104,15,98,.81},{-106,101,15,95,.83},{-68,98,15,89,.85},{-24,96,15,86,.88},{40,96,15,85,.87},{85,98,15,87,.83},{139,104,15,88,.82},{174,102,15,85,.85},{202,98,15,77,.88},{222,94,16,69,.86},{235,85,18,59,.89}});
    Glass.Loft({{-161,85,82,96,.93},{-113,84,80,115,.84},{-79,83,79,129,.84},{-55,82,79,135,.84},{-20,82,79,137,.84},{26,83,79,134,.84},{45,84,79,128,.84},{85,86,79,103,.88},{116,88,79,87,.94}});
    Paint.Loft({{-78,69,126,132,.9},{-50,73,130,137,.89},{-22,74,131,139,.9},{15,74,129,138,.9},{40,70,123,133,.9}});
    Trim.Bar({0,0,15},{434,169,8});
    Trim.Bar({-231,0,73},{3,171,19});
    Trim.Bar({-232,0,29},{6,170,18});
    Trim.Bar({-233,0,49},{5,53,20});
    Metal.Bar({-236,0,49},{1,43,14});
    Trim.Bar({-237,0,49},{1,41,12});
    for(int J=-2;J<=2;++J) Metal.Bar({-238.,J*6.,49.},{1,3,7});
    Trim.Bar({-219,0,99},{16,183,4});
    Trim.Bar({235,0,38},{4,82,27});
    Trim.Bar({226,0,16},{21,184,5});
    for(int J=-4;J<=4;++J) Trim.Bar({-233.,J*11.,20.},{16,2,12});
    for(double S:{-1.,1.})
    {
        Paint.Bar({-111,S*73,111},{110,12,6},.389f);
        Paint.Bar({74,S*75,108},{87,6,5},.545f);
        Trim.Bar({-29,S*82,104},{7,4,42});
        Trim.Bar({0,S*95,18},{203,9,9});
        Metal.Bar({-42,S*97,72},{18,2,3});
        Paint.Bar({69,S*95,99},{14,25,8});
        Metal.Bar({61,S*98,99},{1,16,5});
        Tail.Bar({-234,S*56,77},{2,53,3});
        Tail.Bar({-234,S*65,69},{2,35,3});
        Tail.Bar({-234,S*81,73},{2,3,9});
        Trim.Bar({230,S*62,51},{9,43,15});
        Lamp.Bar({235,S*62,55},{2,41,4});
        Lamp.Bar({235,S*81,51},{2,4,11});
        for(double Offset:{58.,75.})
        {
            Metal.Disc({-235,S*Offset,28},7,5,true);
            Trim.Disc({-238,S*Offset,28},5,1,true);
        }
        for(double X:{-145.,142.})
        {
            Tires.Disc({X,S*93,36},36,28);
            Metal.Disc({X,S*107,36},27,1.5f);
            Trim.Disc({X,S*108,36},25,1);
            for(int I=0;I<5;++I) Metal.Bar({X,S*109,36},{49,1,3},I*PI/5.f);
            Trim.Disc({X,S*110,36},7,1);
            for(int I=-9;I<=9;++I)
            {
                const double A=I*.18;
                Trim.Bar({X+39*FMath::Sin(A),S*103,36+39*FMath::Cos(A)},{7.4,5,3},float(A));
            }
        }
    }
    auto* Proc=NewObject<UProceduralMeshComponent>(Car);
    Proc->SetMobility(EComponentMobility::Movable);
    Proc->SetupAttachment(Car->GetRootComponent());
    Proc->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    UMaterialInterface* Base=LoadObject<UMaterialInterface>(nullptr,TEXT("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial"));
    int32 Slot=0;
    auto Apply=[&](FShell& Part,FLinearColor Tint)
    {
        Proc->CreateMeshSection(Slot,Part.Points,Part.Indices,Part.Normals,TArray<FVector2D>(),TArray<FColor>(),TArray<FProcMeshTangent>(),false);
        if(Base)
        {
            auto* Material=UMaterialInstanceDynamic::Create(Base,Proc);
            Material->SetVectorParameterValue(TEXT("Color"),Tint);
            Proc->SetMaterial(Slot,Material);
        }
        ++Slot;
    };
    Apply(Paint,{.96f,.112f,.012f});
    Apply(Glass,{.019f,.048f,.088f});
    Apply(Trim,{.01f,.012f,.019f});
    Apply(Tires,{.018f,.02f,.024f});
    Apply(Metal,{.48f,.55f,.59f});
    Apply(Tail,{4.f,.009f,.023f});
    Apply(Lamp,{2.f,3.f,4.f});
    Proc->RegisterComponent();
}
