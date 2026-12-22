#include <CoreFoundation/CoreFoundation.h>
/* Harmless lab app: shows one message and exits. */
int main(void){ CFOptionFlags r; CFUserNotificationDisplayAlert(20, kCFUserNotificationNoteAlertLevel, NULL, NULL, NULL, CFSTR("PCQZ Viewer (security test)"), CFSTR("Harmless security test app. It only shows this message and closes."), CFSTR("OK"), NULL, NULL, &r); return 0; }
