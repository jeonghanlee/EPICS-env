/*
 * Device support of the ai record for verify_dev_loader.bash. Each
 * process sets the value to DEVLOADER_DEMO_VALUE without conversion, so
 * a client that reads this value has reached this device support.
 */

#include <dbCommon.h>
#include <devSup.h>
#include <aiRecord.h>
#include <epicsExport.h>

#define DEVLOADER_DEMO_VALUE 42.0
#define AI_NO_CONVERT 2

static long init_record(dbCommon *record)
{
    (void)record;
    return 0;
}

static long read_ai(aiRecord *record)
{
    record->val = DEVLOADER_DEMO_VALUE;
    record->udf = 0;
    return AI_NO_CONVERT;
}

aidset devAiDevloaderDemo = {
    {6, NULL, NULL, init_record, NULL},
    read_ai,
    NULL
};
epicsExportAddress(dset, devAiDevloaderDemo);
