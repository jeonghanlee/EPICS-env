TOP = ..
include $(TOP)/configure/CONFIG
USR_CPPFLAGS += -DUSE_TYPED_DSET
LIBRARY_IOC += devloaderDemo
DBD += devloaderDemo.dbd
devloaderDemo_SRCS += devAiDevloaderDemo.c
devloaderDemo_LIBS += $(EPICS_BASE_IOC_LIBS)
include $(TOP)/configure/RULES
