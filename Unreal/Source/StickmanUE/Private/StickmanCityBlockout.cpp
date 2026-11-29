#include "StickmanCityBlockout.h"
#include "Components/StaticMeshComponent.h"
#include "Components/SceneComponent.h"
#include "UObject/ConstructorHelpers.h"
#include "Materials/MaterialInstanceDynamic.h"

AStickmanCityBlockout::AStickmanCityBlockout()
{
    PrimaryActorTick.bCanEverTick = false;
    SetRootComponent(CreateDefaultSubobject<USceneComponent>(TEXT("SceneRoot")));

    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Sphere(TEXT("/Engine/BasicShapes/Sphere.Sphere"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cylinder(TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));
    static ConstructorHelpers::FObjectFinder<UMaterialInterface> Mat(TEXT("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial"));

    if (Cube.Succeeded()) CubeMesh = Cube.Object;
    if (Sphere.Succeeded()) SphereMesh = Sphere.Object;
    if (Cylinder.Succeeded()) CylinderMesh = Cylinder.Object;
    if (Mat.Succeeded()) BaseMaterial = Mat.Object;
}

void AStickmanCityBlockout::OnConstruction(const FTransform& Transform)
{
    Super::OnConstruction(Transform);
    if (!bBuildOnConstruction || !CubeMesh || !SphereMesh || !CylinderMesh) return;
    ClearGenerated();
    BuildRoadsAndPlaza();
    BuildPark();
    BuildParking();
    BuildBuildings();
}

void AStickmanCityBlockout::ClearGenerated()
{
    TArray<UActorComponent*> Components;
    GetComponents(UStaticMeshComponent::StaticClass(), Components);
    for (UActorComponent* Component : Components)
    {
        if (Component && Component != GetRootComponent())
        {
            Component->DestroyComponent();
        }
    }
}

UStaticMeshComponent* AStickmanCityBlockout::AddPrimitive(UStaticMesh* Mesh,
    const FVector& Location, const FVector& Scale, const FLinearColor& Color, const FRotator& Rotation)
{
    if (!Mesh) return nullptr;
    UStaticMeshComponent* Part = NewObject<UStaticMeshComponent>(this);
    if (!Part) return nullptr;
    Part->SetStaticMesh(Mesh);
    Part->SetMobility(EComponentMobility::Static);
    Part->SetCollisionProfileName(TEXT("BlockAll"));
    Part->SetupAttachment(GetRootComponent());
    Part->SetRelativeLocation(Location * WorldScale);
    Part->SetRelativeRotation(Rotation);
    Part->SetRelativeScale3D(Scale * WorldScale);
    Part->RegisterComponent();
    if (BaseMaterial)
    {
        UMaterialInstanceDynamic* DynamicMat = UMaterialInstanceDynamic::Create(BaseMaterial, Part);
        if (DynamicMat)
        {
            DynamicMat->SetVectorParameterValue(TEXT("Color"), Color);
            DynamicMat->SetVectorParameterValue(TEXT("BaseColor"), Color);
            Part->SetMaterial(0, DynamicMat);
        }
    }
    return Part;
}

void AStickmanCityBlockout::AddTree(const FVector& P, float S)
{
    AddPrimitive(CylinderMesh, P + FVector(0,0,105*S), FVector(0.24*S,0.24*S,1.05*S), FLinearColor(0.25f,0.12f,0.055f));
    AddPrimitive(SphereMesh, P + FVector(0,0,285*S), FVector(1.05*S,0.95*S,1.25*S), FLinearColor(0.055f,0.30f,0.12f));
    AddPrimitive(SphereMesh, P + FVector(65*S,15*S,320*S), FVector(0.72*S,0.70*S,0.85*S), FLinearColor(0.08f,0.40f,0.16f));
}

void AStickmanCityBlockout::AddLamp(const FVector& P)
{
    AddPrimitive(CylinderMesh, P + FVector(0,0,220), FVector(0.07f,0.07f,2.2f), FLinearColor(0.12f,0.14f,0.17f));
    AddPrimitive(SphereMesh, P + FVector(0,0,445), FVector(0.22f,0.22f,0.22f), FLinearColor(1.0f,0.78f,0.38f));
}

void AStickmanCityBlockout::BuildRoadsAndPlaza()
{
    // Central vehicle roundabout: continuous circular asphalt ring with four
    // straight approach arms. The central island is deliberately low and clear.
    AddPrimitive(CubeMesh, FVector(0,0,-42), FVector(42,42,0.65f), FLinearColor(0.105f,0.115f,0.13f));

    // Ring segments form a smooth-looking 360-degree traffic circle.
    constexpr int32 Segments = 48;
    constexpr float RingRadius = 1260.0f;
    for (int32 I=0; I<Segments; ++I)
    {
        const float A = I * (360.0f / Segments);
        const float Rad = FMath::DegreesToRadians(A);
        const FVector P(FMath::Cos(Rad)*RingRadius, FMath::Sin(Rad)*RingRadius, -2);
        AddPrimitive(CubeMesh, P, FVector(2.0f,3.45f,0.10f),
                     FLinearColor(0.105f,0.115f,0.13f), FRotator(0,A+90,0));
    }

    // Four approach roads meet the ring tangentially; no street furniture in lanes.
    AddPrimitive(CubeMesh, FVector(0,2050,-18), FVector(7.0f,12.0f,0.38f), FLinearColor(0.105f,0.115f,0.13f));
    AddPrimitive(CubeMesh, FVector(0,-2050,-18), FVector(7.0f,12.0f,0.38f), FLinearColor(0.105f,0.115f,0.13f));
    AddPrimitive(CubeMesh, FVector(2050,0,-18), FVector(12.0f,7.0f,0.38f), FLinearColor(0.105f,0.115f,0.13f));
    AddPrimitive(CubeMesh, FVector(-2050,0,-18), FVector(12.0f,7.0f,0.38f), FLinearColor(0.105f,0.115f,0.13f));

    // Raised central island with restrained stone edging and a low centerpiece.
    AddPrimitive(CylinderMesh, FVector(0,0,18), FVector(13.0f,13.0f,0.34f), FLinearColor(0.48f,0.49f,0.47f));
    AddPrimitive(CylinderMesh, FVector(0,0,34), FVector(11.9f,11.9f,0.16f), FLinearColor(0.19f,0.31f,0.20f));
    AddPrimitive(CylinderMesh, FVector(0,0,48), FVector(2.1f,2.1f,0.24f), FLinearColor(0.43f,0.45f,0.47f));
    AddPrimitive(SphereMesh, FVector(0,0,88), FVector(0.75f,0.75f,0.75f), FLinearColor(0.68f,0.70f,0.72f));

    // Broken white lane markers follow the circular flow, not the island.
    for (int32 I=0; I<48; I+=2)
    {
        const float A = I * (360.0f / 48.0f);
        const float Rad = FMath::DegreesToRadians(A);
        const FVector P(FMath::Cos(Rad)*1480.0f, FMath::Sin(Rad)*1480.0f, 10);
        AddPrimitive(CubeMesh, P, FVector(0.85f,0.055f,0.025f), FLinearColor(0.86f,0.87f,0.84f),
                     FRotator(0,A+90,0));
    }

    // Clear zebra crossings are placed on the four approaches outside the ring.
    for (int32 I=0; I<7; ++I)
    {
        const float Offset = (I-3)*95.0f;
        AddPrimitive(CubeMesh, FVector(Offset,1900,8), FVector(0.28f,1.5f,0.035f), FLinearColor::White);
        AddPrimitive(CubeMesh, FVector(Offset,-1900,8), FVector(0.28f,1.5f,0.035f), FLinearColor::White);
        AddPrimitive(CubeMesh, FVector(1900,Offset,8), FVector(1.5f,0.28f,0.035f), FLinearColor::White);
        AddPrimitive(CubeMesh, FVector(-1900,Offset,8), FVector(1.5f,0.28f,0.035f), FLinearColor::White);
    }
}

void AStickmanCityBlockout::BuildPark()
{
    // North-west park, separated from the square by a local road.
    AddPrimitive(CubeMesh, FVector(-2600,2550,-24), FVector(13,12,0.45f), FLinearColor(0.20f,0.34f,0.20f));
    AddPrimitive(CubeMesh, FVector(-2600,2550,4), FVector(8.8f,8.0f,0.10f), FLinearColor(0.25f,0.43f,0.24f));

    // Curved-feel loop represented by connected warm stone path segments.
    for (int32 I=0; I<16; ++I)
    {
        const float A = I * 22.5f;
        const FVector P(-2600 + FMath::Cos(FMath::DegreesToRadians(A))*820,
                         2550 + FMath::Sin(FMath::DegreesToRadians(A))*690, 20);
        AddPrimitive(CubeMesh, P, FVector(2.0f,0.75f,0.08f), FLinearColor(0.72f,0.67f,0.56f),
                     FRotator(0, A+90, 0));
    }

    // Dense tree clusters stay inside the park boundary.
    for (int32 X=0; X<7; ++X)
    {
        for (int32 Y=0; Y<6; ++Y)
        {
            const FVector P(-3500 + X*285, 1900 + Y*255, 15);
            if ((X==3 && Y==2) || (X==3 && Y==3)) continue;
            AddTree(P, 0.82f + 0.12f*((X+Y)%3));
        }
    }

    // Play zone, benches, exercise corner and a small water feature.
    AddPrimitive(CubeMesh, FVector(-3150,2920,20), FVector(3.4f,2.5f,0.12f), FLinearColor(0.78f,0.39f,0.20f));
    AddPrimitive(CubeMesh, FVector(-2050,2100,24), FVector(2.5f,1.7f,0.12f), FLinearColor(0.20f,0.30f,0.35f));
    for (int32 I=0; I<5; ++I)
    {
        AddPrimitive(CubeMesh, FVector(-3300 + I*300, 3250, 48), FVector(1.1f,0.18f,0.12f), FLinearColor(0.38f,0.20f,0.10f));
    }
    AddPrimitive(CylinderMesh, FVector(-2600,2550,30), FVector(1.65f,1.65f,0.16f), FLinearColor(0.12f,0.42f,0.58f));
    for (int32 I=0; I<6; ++I)
    {
        AddLamp(FVector(-3600 + I*400, 1650, 0));
        AddLamp(FVector(-3600 + I*400, 3450, 0));
    }
}

void AStickmanCityBlockout::BuildParking()
{
    // Dedicated south-east car park. Access roads stay outside the plaza.
    AddPrimitive(CubeMesh, FVector(2600,-2550,-20), FVector(12,10,0.5f), FLinearColor(0.24f,0.26f,0.28f));
    AddPrimitive(CubeMesh, FVector(2600,-2550,8), FVector(2.2f,9.0f,0.06f), FLinearColor(0.12f,0.13f,0.15f));
    for (int32 Row=0; Row<2; ++Row)
    {
        for (int32 Slot=0; Slot<9; ++Slot)
        {
            const float X = 2050 + Slot*135;
            const float Y = Row==0 ? -2200 : -2900;
            AddPrimitive(CubeMesh, FVector(X,Y,20), FVector(0.035f,2.6f,0.04f), FLinearColor::White);
            AddPrimitive(CubeMesh, FVector(X+105,Y,20), FVector(0.035f,2.6f,0.04f), FLinearColor::White);
        }
    }
    // Accessible bays close to the protected pedestrian route.
    AddPrimitive(CubeMesh, FVector(1900,-2050,20), FVector(1.2f,2.6f,0.05f), FLinearColor(0.12f,0.42f,0.90f));
    AddPrimitive(CubeMesh, FVector(2035,-2050,20), FVector(1.2f,2.6f,0.05f), FLinearColor(0.12f,0.42f,0.90f));
    AddPrimitive(CubeMesh, FVector(2600,-1650,-18), FVector(10,1.2f,0.4f), FLinearColor(0.12f,0.13f,0.15f));
    for (int32 I=0; I<5; ++I) AddLamp(FVector(2150 + I*220,-3250,0));
}

void AStickmanCityBlockout::BuildBuildings()
{
    const FLinearColor Concrete(0.47f,0.50f,0.54f);
    const FLinearColor Glass(0.12f,0.28f,0.38f);
    const FVector Sites[] = {
        FVector(-2700,500,0), FVector(2700,500,0),
        FVector(-2700,-700,0), FVector(2700,900,0),
        FVector(500,3100,0), FVector(900,-3100,0)
    };
    for (int32 I=0; I<UE_ARRAY_COUNT(Sites); ++I)
    {
        const float H = 650 + (I%3)*240;
        AddPrimitive(CubeMesh, Sites[I] + FVector(0,0,H), FVector(5.2f,4.4f,H/100.0f), Concrete);
        for (int32 Floor=0; Floor<4; ++Floor)
        {
            AddPrimitive(CubeMesh, Sites[I] + FVector(0,-445,180 + Floor*170),
                         FVector(3.8f,0.06f,0.55f), Glass);
        }
        AddPrimitive(CubeMesh, Sites[I] + FVector(0,0,H*2+25), FVector(5.35f,4.55f,0.18f),
                     FLinearColor(0.18f,0.20f,0.24f));
    }
}
