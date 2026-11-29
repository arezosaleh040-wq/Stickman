#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "StickmanPlayerHome.generated.h"

class UStaticMesh;
class UStaticMeshComponent;
class USceneComponent;
class UMaterialInterface;

UCLASS()
class STICKMANUE_API AStickmanPlayerHome : public AActor
{
    GENERATED_BODY()

public:
    AStickmanPlayerHome();
    virtual void Tick(float DeltaSeconds) override;

    UFUNCTION(BlueprintCallable, Category="Player Home|Interaction")
    void InteractWithFrontDoor();

protected:
    virtual void OnConstruction(const FTransform& Transform) override;

private:
    UPROPERTY(EditAnywhere, Category="Player Home|Layout")
    bool bBuildOnConstruction = true;

    UPROPERTY(EditAnywhere, Category="Player Home|Visuals")
    bool bShowGreenHomeMarker = true;

    UPROPERTY()
    UStaticMesh* CubeMesh = nullptr;

    UPROPERTY()
    UStaticMesh* SphereMesh = nullptr;

    UPROPERTY()
    UStaticMesh* CylinderMesh = nullptr;

    UPROPERTY()
    UMaterialInterface* BaseMaterial = nullptr;

    UPROPERTY()
    USceneComponent* DoorPivot = nullptr;

    UPROPERTY()
    USceneComponent* MarkerPivot = nullptr;

    UPROPERTY()
    UStaticMeshComponent* HomeMarker = nullptr;

    bool bDoorOpen = false;
    float DoorYaw = 0.0f;
    float MarkerPhase = 0.0f;

    void ClearGenerated();
    UStaticMeshComponent* AddPart(UStaticMesh* Mesh, const FVector& Location,
        const FVector& Scale, const FLinearColor& Color,
        const FRotator& Rotation = FRotator::ZeroRotator,
        USceneComponent* Parent = nullptr, bool bBlockCollision = false);
    void AddWall(const FVector& Location, const FVector& Scale, const FLinearColor& Color);
    void BuildExterior();
    void BuildGroundFloor();
    void BuildUpperFloor();
    void BuildKitchen();
    void BuildLivingRoom();
    void BuildStairs();
    void BuildGreenHomeMarker();
};
