#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "StickmanCityBlockout.generated.h"

class UStaticMesh;
class UMaterialInterface;

UCLASS()
class STICKMANUE_API AStickmanCityBlockout : public AActor
{
    GENERATED_BODY()

public:
    AStickmanCityBlockout();

protected:
    virtual void OnConstruction(const FTransform& Transform) override;

private:
    UPROPERTY(EditAnywhere, Category="City|Layout")
    bool bBuildOnConstruction = true;

    UPROPERTY(EditAnywhere, Category="City|Layout", meta=(ClampMin="0.5", ClampMax="2.0"))
    float WorldScale = 1.0f;

    UPROPERTY()
    UStaticMesh* CubeMesh;

    UPROPERTY()
    UStaticMesh* SphereMesh;

    UPROPERTY()
    UStaticMesh* CylinderMesh;

    UPROPERTY()
    UMaterialInterface* BaseMaterial;

    void ClearGenerated();
    UStaticMeshComponent* AddPrimitive(UStaticMesh* Mesh, const FVector& Location,
        const FVector& Scale, const FLinearColor& Color, const FRotator& Rotation = FRotator::ZeroRotator);
    void AddTree(const FVector& Location, float Size);
    void AddLamp(const FVector& Location);
    void BuildRoadsAndPlaza();
    void BuildPark();
    void BuildParking();
    void BuildBuildings();
};
