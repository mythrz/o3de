#include "Tests/Clients/${Name}ModuleTestImpl.h"

import ${NameLower}.core;

namespace ${Name}::TestImpl
{
    int RunCoreSmokeCheck() noexcept
    {
        try
        {
            return ${Name}Core::Add(20, 22);
        }
        catch (...)
        {
            return -1;
        }
    }
}
