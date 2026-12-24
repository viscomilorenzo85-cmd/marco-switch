ifeq ($(strip $(DEVKITPRO)),)
$(error "Please set DEVKITPRO in your environment")
endif

TOPDIR ?= $(CURDIR)
include $(DEVKITPRO)/libnx/switch_rules

TARGET      := MarcoSwitchNormal
BUILD       := build
SOURCES     := source
INCLUDES    := include libs/libtesla/include
ARCH        := -march=armv8-a+crc+crypto -mtune=cortex-a57 -mtp=soft -fPIE
CFLAGS      := -g -Wall -O2 -ffunction-sections $(ARCH) -D__SWITCH__
CXXFLAGS    := $(CFLAGS) -fno-exceptions -std=gnu++20
LDFLAGS     := -specs=$(DEVKITPRO)/libnx/switch.specs -g $(ARCH) -L$(LIBNX)/lib -L$(PORTLIBS)/lib
LIBS        := -lnx

export OUTPUT   := $(TOPDIR)/$(TARGET)
export VPATH    := $(foreach dir,$(SOURCES),$(TOPDIR)/$(dir))
export DEPSDIR  := $(TOPDIR)/$(BUILD)

CPPFILES    := $(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.cpp)))
export OFILES   := $(CPPFILES:.cpp=.o)
export INCLUDE  := $(foreach dir,$(INCLUDES),-I$(TOPDIR)/$(dir)) -I$(LIBNX)/include -I$(PORTLIBS)/include

.PHONY: all clean
all: $(BUILD) $(OUTPUT).ovl

$(BUILD):
	mkdir -p $@

$(OUTPUT).ovl: $(OUTPUT).elf
	nacptool --create "$(TARGET)" "Custom" "1.0.0" $(OUTPUT).nacp
	elf2nro $< $@ --nacp=$(OUTPUT).nacp

$(OUTPUT).elf: $(OFILES)
	$(CXX) $(LDFLAGS) $(OFILES) $(LIBS) -o $@

%.o: %.cpp
	$(CXX) -MMD -MP -MF $(DEPSDIR)/$*.d $(CXXFLAGS) $(INCLUDE) -c $< -o $@

clean:
	rm -fr $(BUILD) $(OUTPUT).elf $(OUTPUT).ovl $(OUTPUT).nacp
