#include "StickmanPlayerHome.h"
#include "Components/SceneComponent.h"
#include "Components/StaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"
#include "Materials/MaterialInstanceDynamic.h"

AStickmanPlayerHome::AStickmanPlayerHome()
{
    PrimaryActorTick.bCanEverTick = true;
    SetRootComponent(CreateDefaultSubobject<USceneComponent>(TEXT("HomeRoot")));

    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Sphere(TEXT("/Engine/BasicShapes/Sphere.Sphere"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cylinder(TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));
    static ConstructorHelpers::FObjectFinder<UMaterialInterface> Mat(TEXT("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial"));
    if (Cube.Succeeded()) CubeMesh = Cube.Object;
    if (Sphere.Succeeded()) SphereMesh = Sphere.Object;
    if (Cylinder.Succeeded()) CylinderMesh = Cylinder.Object;
    if (Mat.Succeeded()) BaseMaterial = Mat.Object;
}

void AStickmanPlayerHome::OnConstruction(const FTransform& Transform)
{
    Super::OnConstruction(Transform);
    if (!bBuildOnConstruction || !CubeMesh || !SphereMesh || !CylinderMesh) return;
    ClearGenerated();
    DoorPivot = nullptr;
    HomeMarker = nullptr;
    MarkerPivot = nullptr;
    BuildExterior();
    BuildGroundFloor();
    BuildUpperFloor();
    BuildKitchen();
    BuildLivingRoom();
    BuildStairs();
    if (bShowGreenHomeMarker) BuildGreenHomeMarker();
}

void AStickmanPlayerHome::ClearGenerated()
{
    TArray<UActorComponent*> Components;
    GetComponents(UStaticMeshComponent::StaticClass(), Components);
    for (UActorComponent* Component : Components)
        if (Component) Component->DestroyComponent();

    TArray<UActorComponent*> SceneComponents;
    GetComponents(USceneComponent::StaticClass(), SceneComponents);
    for (UActorComponent* Component : SceneComponents)
        if (Component && Component != GetRootComponent()) Component->DestroyComponent();
}

UStaticMeshComponent* AStickmanPlayerHome::AddPart(UStaticMesh* Mesh, const FVector& Location,
    const FVector& Scale, const FLinearColor& Color, const FRotator& Rotation, USceneComponent* Parent, bool bBlockCollision)
{
    if (!Mesh) return nullptr;
    UStaticMeshComponent* Part = NewObject<UStaticMeshComponent>(this);
    if (!Part) return nullptr;
    Part->SetStaticMesh(Mesh);
    Part->SetMobility(EComponentMobility::Movable);
    Part->SetCollisionEnabled(bBlockCollision ? ECollisionEnabled::QueryAndPhysics : ECollisionEnabled::NoCollision);
    if (bBlockCollision) Part->SetCollisionProfileName(TEXT("BlockAll"));
    Part->SetupAttachment(Parent ? Parent : GetRootComponent());
    Part->SetRelativeLocation(Location);
    Part->SetRelativeRotation(Rotation);
    Part->SetRelativeScale3D(Scale);
    Part->RegisterComponent();
    if (BaseMaterial)
    {
        UMaterialInstanceDynamic* MI = UMaterialInstanceDynamic::Create(BaseMaterial, Part);
        if (MI)
        {
            MI->SetVectorParameterValue(TEXT("Color"), Color);
            MI->SetVectorParameterValue(TEXT("BaseColor"), Color);
            Part->SetMaterial(0, MI);
        }
    }
    return Part;
}

void AStickmanPlayerHome::AddWall(const FVector& P, const FVector& S, const FLinearColor& C)
{
    AddPart(CubeMesh, P, S, C, FRotator::ZeroRotator, nullptr, true);
}

void AStickmanPlayerHome::BuildExterior()
{
    const FLinearColor Stone(0.62f, 0.55f, 0.45f);
    const FLinearColor Roof(0.16f, 0.20f, 0.26f);
    const FLinearColor Trim(0.88f, 0.82f, 0.68f);
    const FLinearColor Glass(0.08f, 0.25f, 0.34f);
    const FLinearColor Wood(0.25f, 0.12f, 0.065f);

    AddPart(CubeMesh, FVector(0,0,-24), FVector(7.8f,6.2f,0.24f), FLinearColor(0.30f,0.31f,0.32f));
    AddPart(CubeMesh, FVector(0,0,660), FVector(7.8f,6.2f,0.20f), Roof);
    AddPart(CubeMesh, FVector(0,0,1290), FVector(7.8f,6.2f,0.20f), Roof);
    AddWall(FVector(-760,0,325), FVector(0.18f,6.0f,3.25f), Stone);
    AddWall(FVector(760,0,325), FVector(0.18f,6.0f,3.25f), Stone);
    AddWall(FVector(0,590,325), FVector(7.8f,0.18f,3.25f), Stone);
    AddWall(FVector(-760,0,970), FVector(0.18f,6.0f,3.25f), Stone);
    AddWall(FVector(760,0,970), FVector(0.18f,6.0f,3.25f), Stone);
    AddWall(FVector(0,590,970), FVector(7.8f,0.18f,3.25f), Stone);

    // Front facade leaves a real opening for the hinged entrance door.
    AddWall(FVector(-510,-590,325), FVector(2.5f,0.18f,3.25f), Stone);
    AddWall(FVector(510,-590,325), FVector(2.5f,0.18f,3.25f), Stone);
    AddWall(FVector(0,-590,590), FVector(2.6f,0.18f,0.65f), Stone);
    AddPart(CubeMesh, FVector(-510,-604,350), FVector(2.0f,0.035f,2.35f), Glass);
    AddPart(CubeMesh, FVector(510,-604,350), FVector(2.0f,0.035f,2.35f), Glass);
    AddPart(CubeMesh, FVector(0,-690,18), FVector(2.4f,1.2f,0.18f), Trim);
    AddPart(CubeMesh, FVector(0,-710,650), FVector(3.0f,1.2f,0.16f), Roof);
    AddPart(CubeMesh, FVector(-290,-700,320), FVector(0.12f,0.12f,3.2f), Trim);
    AddPart(CubeMesh, FVector(290,-700,320), FVector(0.12f,0.12f,3.2f), Trim);

    DoorPivot = NewObject<USceneComponent>(this, TEXT("FrontDoorHinge"));
    DoorPivot->SetupAttachment(GetRootComponent());
    DoorPivot->SetRelativeLocation(FVector(-150,-590,0));
    DoorPivot->RegisterComponent();
    AddPart(CubeMesh, FVector(150,0,310), FVector(1.5f,0.10f,3.05f), Wood, FRotator::ZeroRotator, DoorPivot, true);
    AddPart(SphereMesh, FVector(275,-18,310), FVector(0.09f,0.09f,0.09f), FLinearColor(0.85f,0.66f,0.22f), FRotator::ZeroRotator, DoorPivot);

    for (int32 Floor=0; Floor<2; ++Floor)
    {
        const float Z = Floor == 0 ? 330.0f : 975.0f;
        AddPart(CubeMesh, FVector(-510,-612,Z), FVector(2.12f,0.055f,2.48f), Trim);
        AddPart(CubeMesh, FVector(510,-612,Z), FVector(2.12f,0.055f,2.48f), Trim);
        AddPart(CubeMesh, FVector(-510,-620,Z), FVector(1.92f,0.035f,2.25f), Glass);
        AddPart(CubeMesh, FVector(510,-620,Z), FVector(1.92f,0.035f,2.25f), Glass);
    }
    AddPart(CubeMesh, FVector(0,-600,665), FVector(7.7f,0.12f,0.12f), Trim);
}

void AStickmanPlayerHome::BuildGroundFloor()
{
    const FLinearColor Floor(0.64f,0.57f,0.46f);
    const FLinearColor Wall(0.82f,0.79f,0.72f);
    AddPart(CubeMesh, FVector(0,0,5), FVector(7.45f,5.75f,0.10f), Floor, FRotator::ZeroRotator, nullptr, true);
    AddWall(FVector(-260,110,325), FVector(0.10f,4.5f,3.15f), Wall);
    AddWall(FVector(390,260,325), FVector(3.2f,0.10f,3.15f), Wall);
    AddWall(FVector(0,575,325), FVector(7.4f,0.10f,3.15f), Wall);
    AddPart(CubeMesh, FVector(-470,-180,24), FVector(1.25f,0.85f,0.16f), FLinearColor(0.40f,0.24f,0.15f));
    AddPart(CubeMesh, FVector(360,-180,18), FVector(1.8f,0.72f,0.12f), FLinearColor(0.48f,0.34f,0.23f));
}

void AStickmanPlayerHome::BuildKitchen()
{
    const FLinearColor Cabinet(0.22f,0.29f,0.34f);
    const FLinearColor Counter(0.72f,0.72f,0.68f);
    const FLinearColor Steel(0.38f,0.42f,0.45f);
    const FLinearColor Appliance(0.12f,0.15f,0.18f);

    AddPart(CubeMesh, FVector(-510,300,105), FVector(1.65f,1.05f,0.95f), Cabinet);
    AddPart(CubeMesh, FVector(-510,300,205), FVector(1.72f,1.10f,0.10f), Counter);
    AddPart(CubeMesh, FVector(-690,70,105), FVector(0.72f,1.25f,0.95f), Cabinet);
    AddPart(CubeMesh, FVector(-690,70,205), FVector(0.76f,1.30f,0.10f), Counter);
    AddPart(CubeMesh, FVector(-510,300,430), FVector(1.62f,0.34f,0.72f), Cabinet);
    AddPart(CubeMesh, FVector(-690,70,430), FVector(0.68f,0.34f,0.72f), Cabinet);
    AddPart(CubeMesh, FVector(-510,255,220), FVector(0.46f,0.34f,0.025f), Steel);
    AddPart(CubeMesh, FVector(-690,65,225), FVector(0.48f,0.58f,0.045f), Appliance);
    AddPart(CubeMesh, FVector(-690,65,242), FVector(0.08f,0.08f,0.025f), Steel);
    AddPart(CubeMesh, FVector(-680,430,260), FVector(0.68f,0.70f,1.15f), Appliance);
    AddPart(CubeMesh, FVector(-390,0,90), FVector(1.4f,0.72f,0.72f), Cabinet);
    AddPart(CubeMesh, FVector(-390,0,165), FVector(1.48f,0.78f,0.08f), Counter);
    // Kitchen detail pass: cabinet fronts, pulls, cooktop, oven, sink and faucet.
    for (int32 I=0; I<4; ++I)
    {
        const float X = -650.0f + I*92.0f;
        AddPart(CubeMesh, FVector(X,245,112), FVector(0.38f,0.025f,0.68f), FLinearColor(0.29f,0.37f,0.42f));
        AddPart(CubeMesh, FVector(X+24,215,112), FVector(0.035f,0.025f,0.20f), Steel);
        AddPart(CubeMesh, FVector(X,245,390), FVector(0.38f,0.025f,0.58f), FLinearColor(0.31f,0.39f,0.44f));
    }
    for (int32 I=0; I<4; ++I)
        AddPart(CylinderMesh, FVector(-560 + (I%2)*95,245 + (I/2)*65,232), FVector(0.10f,0.10f,0.025f), FLinearColor(0.18f,0.20f,0.22f));
    AddPart(CubeMesh, FVector(-510,250,72), FVector(0.58f,0.055f,0.48f), Appliance);
    AddPart(CubeMesh, FVector(-510,210,72), FVector(0.08f,0.035f,0.22f), Steel);
    AddPart(CubeMesh, FVector(-690,40,250), FVector(0.035f,0.035f,0.42f), Steel);
    AddPart(CubeMesh, FVector(-690,20,270), FVector(0.035f,0.16f,0.035f), Steel);
    AddPart(CubeMesh, FVector(-680,430,260), FVector(0.04f,0.06f,0.72f), Steel);
}

void AStickmanPlayerHome::BuildLivingRoom()
{
    const FLinearColor Sofa(0.36f,0.20f,0.15f);
    const FLinearColor Wood(0.28f,0.16f,0.09f);
    const FLinearColor Dark(0.055f,0.07f,0.085f);
    AddPart(CubeMesh, FVector(390,-220,105), FVector(1.95f,0.62f,0.82f), Sofa);
    AddPart(CubeMesh, FVector(390,-270,190), FVector(1.95f,0.22f,0.30f), Sofa);
    AddPart(CubeMesh, FVector(390,-470,55), FVector(1.2f,0.62f,0.12f), Wood);
    AddPart(CubeMesh, FVector(390,80,260), FVector(1.35f,0.10f,0.78f), Dark);
    AddPart(CubeMesh, FVector(390,80,65), FVector(1.55f,0.35f,0.48f), Wood);
    AddPart(CubeMesh, FVector(0,-230,12), FVector(2.5f,1.7f,0.025f), FLinearColor(0.48f,0.37f,0.27f));
    AddPart(CubeMesh, FVector(40,390,80), FVector(0.85f,0.30f,0.62f), Wood);
    for (int32 I=0; I<4; ++I)
        AddPart(CubeMesh, FVector(-40 + (I%2)*160, 330 + (I/2)*120, 38), FVector(0.22f,0.22f,0.38f), Sofa);
    // Cushions, side tables and a warm floor lamp.
    AddPart(CubeMesh, FVector(260,-260,190), FVector(0.32f,0.18f,0.20f), FLinearColor(0.78f,0.66f,0.48f));
    AddPart(CubeMesh, FVector(510,-260,190), FVector(0.32f,0.18f,0.20f), FLinearColor(0.78f,0.66f,0.48f));
    AddPart(CylinderMesh, FVector(600,-350,135), FVector(0.12f,0.12f,1.15f), Wood);
    AddPart(CylinderMesh, FVector(600,-350,260), FVector(0.42f,0.42f,0.22f), FLinearColor(0.92f,0.76f,0.48f));
    AddPart(CubeMesh, FVector(520,130,42), FVector(0.62f,0.52f,0.08f), Wood);
    AddPart(CubeMesh, FVector(520,130,85), FVector(0.52f,0.42f,0.08f), FLinearColor(0.38f,0.25f,0.16f));
}

void AStickmanPlayerHome::BuildUpperFloor()
{
    const FLinearColor Floor(0.52f,0.43f,0.33f);
    const FLinearColor Wall(0.83f,0.80f,0.73f);
    AddPart(CubeMesh, FVector(0,0,665), FVector(7.45f,5.75f,0.10f), Floor, FRotator::ZeroRotator, nullptr, true);
    AddWall(FVector(0,0,970), FVector(0.10f,5.5f,3.0f), Wall);
    AddWall(FVector(390,100,970), FVector(3.2f,0.10f,3.0f), Wall);
    AddPart(CubeMesh, FVector(-400,230,735), FVector(1.9f,1.35f,0.22f), FLinearColor(0.32f,0.25f,0.20f));
    AddPart(CubeMesh, FVector(-400,230,785), FVector(1.82f,1.28f,0.16f), FLinearColor(0.84f,0.82f,0.75f));
    AddPart(CubeMesh, FVector(-400,360,850), FVector(1.95f,0.12f,0.70f), FLinearColor(0.25f,0.16f,0.12f));
    AddPart(CubeMesh, FVector(-650,0,770), FVector(0.52f,0.48f,0.72f), FLinearColor(0.30f,0.20f,0.13f));
    AddPart(CubeMesh, FVector(-100,390,850), FVector(0.82f,0.52f,1.45f), FLinearColor(0.28f,0.32f,0.38f));
    AddPart(CubeMesh, FVector(430,350,735), FVector(1.55f,0.55f,0.18f), FLinearColor(0.30f,0.20f,0.13f));
    AddPart(CubeMesh, FVector(430,350,810), FVector(0.10f,0.10f,0.72f), FLinearColor(0.18f,0.22f,0.27f));
    AddPart(CubeMesh, FVector(550,-180,735), FVector(0.75f,0.48f,0.18f), FLinearColor(0.33f,0.25f,0.19f));
    AddPart(CubeMesh, FVector(550,-180,780), FVector(0.70f,0.42f,0.12f), FLinearColor(0.80f,0.80f,0.75f));
    // Bedroom finish: headboard, bedside tables, lamps and wardrobe panels.
    AddPart(CubeMesh, FVector(-400,100,850), FVector(2.05f,0.14f,0.90f), FLinearColor(0.25f,0.16f,0.12f));
    AddPart(CubeMesh, FVector(-560,180,730), FVector(0.48f,0.48f,0.36f), FLinearColor(0.30f,0.20f,0.14f));
    AddPart(CubeMesh, FVector(-240,180,730), FVector(0.48f,0.48f,0.36f), FLinearColor(0.30f,0.20f,0.14f));
    AddPart(CylinderMesh, FVector(-560,180,800), FVector(0.12f,0.12f,0.30f), FLinearColor(0.92f,0.78f,0.54f));
    AddPart(CylinderMesh, FVector(-240,180,800), FVector(0.12f,0.12f,0.30f), FLinearColor(0.92f,0.78f,0.54f));
    for (int32 I=0; I<3; ++I)
        AddPart(CubeMesh, FVector(-670 + I*115,555,820), FVector(0.48f,0.08f,0.85f), FLinearColor(0.34f,0.25f,0.18f));
    AddPart(CubeMesh, FVector(420,510,820), FVector(1.05f,0.48f,0.08f), FLinearColor(0.26f,0.18f,0.12f));
}

void AStickmanPlayerHome::BuildStairs()
{
    const FLinearColor Stair(0.34f,0.23f,0.15f);
    for (int32 I=0; I<13; ++I)
    {
        const float Z = 28.0f + I*49.0f;
        const float Y = -420.0f + I*65.0f;
        AddPart(CubeMesh, FVector(590,Y,Z), FVector(0.95f,0.42f,0.12f), Stair, FRotator::ZeroRotator, nullptr, true);
    }
}

void AStickmanPlayerHome::BuildGreenHomeMarker()
{
    const FLinearColor Green(0.04f,0.92f,0.16f);
    MarkerPivot = NewObject<USceneComponent>(this, TEXT("GreenHomeMarkerPivot"));
    MarkerPivot->SetupAttachment(GetRootComponent());
    MarkerPivot->SetRelativeLocation(FVector(0,-930,170));
    MarkerPivot->RegisterComponent();

    // All body parts share one pivot, so the complete stick figure floats together.
    HomeMarker = AddPart(SphereMesh, FVector(0,0,150), FVector(0.16f,0.16f,0.16f), Green,
        FRotator::ZeroRotator, MarkerPivot);
    AddPart(CylinderMesh, FVector(0,0,65), FVector(0.11f,0.11f,0.48f), Green,
        FRotator::ZeroRotator, MarkerPivot);
    AddPart(CylinderMesh, FVector(-38,0,75), FVector(0.055f,0.055f,0.34f), Green,
        FRotator(0,0,-35), MarkerPivot);
    AddPart(CylinderMesh, FVector(38,0,75), FVector(0.055f,0.055f,0.34f), Green,
        FRotator(0,0,35), MarkerPivot);
    AddPart(CylinderMesh, FVector(-22,0,-8), FVector(0.065f,0.065f,0.34f), Green,
        FRotator(0,0,-12), MarkerPivot);
    AddPart(CylinderMesh, FVector(22,0,-8), FVector(0.065f,0.065f,0.34f), Green,
        FRotator(0,0,12), MarkerPivot);
    AddPart(CylinderMesh, FVector(0,0,-42), FVector(0.28f,0.28f,0.035f),
        FLinearColor(0.03f,0.30f,0.08f), FRotator::ZeroRotator, MarkerPivot);
}

void AStickmanPlayerHome::InteractWithFrontDoor()
{
    bDoorOpen = !bDoorOpen;
}

void AStickmanPlayerHome::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    const float TargetYaw = bDoorOpen ? 100.0f : 0.0f;
    DoorYaw = FMath::FInterpTo(DoorYaw, TargetYaw, DeltaSeconds, 3.0f);
    if (DoorPivot) DoorPivot->SetRelativeRotation(FRotator(0, DoorYaw, 0));

    MarkerPhase += DeltaSeconds * 2.4f;
    if (MarkerPivot)
    {
        const FVector Base(0,-930,170);
        MarkerPivot->SetRelativeLocation(Base + FVector(0,0,FMath::Sin(MarkerPhase)*24.0f));
    }
}
