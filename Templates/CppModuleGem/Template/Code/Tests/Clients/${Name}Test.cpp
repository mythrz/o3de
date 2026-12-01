#include <AzTest/AzTest.h>
#include "Bridge/${Name}Bridge.h"
#include "Tests/Clients/${Name}ModuleTestImpl.h"

namespace ${Name}
{
    TEST(${Name}BridgeTest, AddViaBridgeAndTestImpl)
    {
        EXPECT_EQ(Bridge::Add(20, 22), 42);
        EXPECT_EQ(TestImpl::RunCoreSmokeCheck(), 42);
    }
}

AZ_UNIT_TEST_HOOK(DEFAULT_UNIT_TEST_ENV);
