// The iOS SDK has no <sys/random.h>, which MuPDF includes on Apple systems for
// getentropy(). arc4random_buf() is public there and cannot fail.
#pragma once
#include <stdlib.h>

#define getentropy(buffer, size) (arc4random_buf((buffer), (size)), 0)
