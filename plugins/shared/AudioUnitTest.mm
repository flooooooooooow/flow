#import <AudioToolbox/AudioToolbox.h>
#import <Cocoa/Cocoa.h>
#include <dlfcn.h>
#include <cstdio>
#include <cstdlib>
#include <string>

// Register the exact build in this process, independently of the system AU cache.
int main (int argc, char** argv)
{
    if (argc != 4) return 1;
    @autoreleasepool
    {
        [NSApplication sharedApplication];
        NSBundle* bundle = [NSBundle bundleWithPath:[NSString stringWithUTF8String:argv[1]]];
        NSDictionary* info = [[bundle objectForInfoDictionaryKey:@"AudioComponents"] firstObject];
        if (! info || ! [info[@"subtype"] isEqualToString:[NSString stringWithUTF8String:argv[2]]]
                   || ! [info[@"manufacturer"] isEqualToString:@"Flwr"]
                   || ! [info[@"type"] isEqualToString:@"aufx"]) return 2;

        auto handle = dlopen (bundle.executablePath.fileSystemRepresentation, RTLD_NOW | RTLD_LOCAL);
        if (! handle) { std::fprintf (stderr, "%s\n", dlerror()); return 3; }
        NSString* symbol = info[@"factoryFunction"];
        if (! symbol.length) return 4;
        auto factory = reinterpret_cast<AudioComponentFactoryFunction> (dlsym (handle, symbol.UTF8String));
        if (! factory) return 5;
        UInt32 subtype = 0;
        for (auto ch : std::string (argv[2]))
            subtype = (subtype << 8) | static_cast<unsigned char> (ch);
        AudioComponentDescription desc { 'aufx', subtype, 'Flwr', 0, 0 };
        auto component = AudioComponentRegister (&desc, (CFStringRef) info[@"name"],
                                                  [info[@"version"] unsignedIntValue], factory);
        if (! component) return 6;
        AudioComponentInstance instance = nullptr;
        if (AudioComponentInstanceNew (component, &instance)) return 7;
        if (AudioUnitInitialize (instance)) return 8;
        UInt32 bytes = 0;
        auto status = AudioUnitGetPropertyInfo (instance, kAudioUnitProperty_ParameterList,
                                                kAudioUnitScope_Global, 0, &bytes, nullptr);
        if (AudioUnitUninitialize (instance) || AudioComponentInstanceDispose (instance)) return 9;
        std::printf ("%s exposed %zu parameters\n", argv[2], bytes / sizeof (AudioUnitParameterID));
        return status != noErr || bytes != std::atoi (argv[3]) * sizeof (AudioUnitParameterID);
    }
}
