import { Stack } from "expo-router";
import { useFonts } from "expo-font";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import {
  Oswald_400Regular,
  Oswald_600SemiBold,
  Oswald_700Bold,
} from "@expo-google-fonts/oswald";
import { COLORS } from "../constants/theme";
export default function RootLayout() {
  const insets = useSafeAreaInsets();
  const [fontsLoaded] = useFonts({
    Oswald_400Regular,
    Oswald_600SemiBold,
    Oswald_700Bold,
  });

  if (!fontsLoaded) return null;

  return (
    // No navigation header: each screen draws its own title bar.
    // Back navigation uses the browser's back button on web, and the
    // system back gesture or button on phones.
    <Stack
      screenOptions={{
        headerShown: false,
        // Keep screens clear of the phone's status bar and notch
        // (the inset is 0 on web). Matches the title bars' color.
        contentStyle: {
          paddingTop: insets.top,
          backgroundColor: COLORS.card,
        },
      }}
    >
      {/* Bottom-tab screens: no swipe-back gesture between tabs */}
      <Stack.Screen name="home" options={{ gestureEnabled: false }} />
      <Stack.Screen name="leagues" options={{ gestureEnabled: false }} />
      <Stack.Screen name="profile" options={{ gestureEnabled: false }} />
    </Stack>
  );
}
