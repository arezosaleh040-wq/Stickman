#include "StickmanUEGameMode.h"
#include "StickmanUECharacter.h"

AStickmanUEGameMode::AStickmanUEGameMode()
{
    DefaultPawnClass = AStickmanUECharacter::StaticClass();
}
