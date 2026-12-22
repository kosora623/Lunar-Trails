using LunarTrails.Core.Settings;
using LunarTrails.Core.Timing;
using NUnit.Framework;

namespace LunarTrails.Core.Tests
{
    public class GameSettingsTests
    {
        [Test]
        public void Sanitize_ClampsValuesIntoRange()
        {
            var s = new GameSettings { offsetMs = 9999, scrollSpeed = 1000f, pixelsPerLane = 1f };
            s.Sanitize();
            Assert.AreEqual(PlayerOffset.MaxMs, s.offsetMs);
            Assert.AreEqual(GameSettings.MaxScrollSpeed, s.scrollSpeed);
            Assert.AreEqual(GameSettings.MinPixelsPerLane, s.pixelsPerLane);
        }

        [Test]
        public void Sanitize_NaNBecomesDefault()
        {
            var s = new GameSettings { scrollSpeed = float.NaN };
            s.Sanitize();
            Assert.AreEqual(new GameSettings().scrollSpeed, s.scrollSpeed);
        }

        [TestCase("S,D,F")]          // 数が足りない
        [TestCase("S,D,F,J,K,")]     // 空がある
        [TestCase("S,S,F,J,K,L")]    // 重複
        public void Sanitize_InvalidKeysResetToDefault(string keys)
        {
            var s = new GameSettings { laneKeys = keys.Split(',') };
            s.Sanitize();
            CollectionAssert.AreEqual(GameSettings.DefaultLaneKeys, s.laneKeys);
        }

        [Test]
        public void Sanitize_NullKeysResetToDefault()
        {
            var s = new GameSettings { laneKeys = null };
            s.Sanitize();
            CollectionAssert.AreEqual(GameSettings.DefaultLaneKeys, s.laneKeys);
        }

        [Test]
        public void SetLaneKey_NewKey_Replaces()
        {
            var s = new GameSettings();
            s.SetLaneKey(0, "A");
            CollectionAssert.AreEqual(new[] { "A", "D", "F", "J", "K", "L" }, s.laneKeys);
        }

        [Test]
        public void SetLaneKey_KeyUsedByAnotherLane_Swaps()
        {
            var s = new GameSettings();
            s.SetLaneKey(0, "L");
            CollectionAssert.AreEqual(new[] { "L", "D", "F", "J", "K", "S" }, s.laneKeys);
        }

        [Test]
        public void Clone_DoesNotShareKeys()
        {
            var s = new GameSettings();
            var copy = s.Clone();
            copy.SetLaneKey(0, "A");
            Assert.AreEqual("S", s.laneKeys[0]);
        }

        [Test]
        public void DefaultKeys_AreNotChangedBySettings()
        {
            var s = new GameSettings();
            s.SetLaneKey(0, "A");
            Assert.AreEqual("S", GameSettings.DefaultLaneKeys[0]);
        }

        // ---- キー 2（1 レーンに 2 つ目のキー） ----

        [Test]
        public void SecondKeys_DefaultIsNone()
        {
            var s = new GameSettings();
            CollectionAssert.AreEqual(new[] { "", "", "", "", "", "" }, s.laneKeys2);
            CollectionAssert.AreEqual(new[] { "S" }, s.KeysOf(0));
        }

        [Test]
        public void SetSecondKey_NewKey_AddsToLane()
        {
            var s = new GameSettings();
            Assert.IsTrue(s.SetLaneKey(0, 1, "A"));
            Assert.AreEqual("A", s.laneKeys2[0]);
            CollectionAssert.AreEqual(new[] { "S", "A" }, s.KeysOf(0));
        }

        [Test]
        public void SetSecondKey_UsedAsAnotherSecondKey_Moves()
        {
            var s = new GameSettings();
            s.SetLaneKey(0, 1, "A");
            s.SetLaneKey(1, 1, "A");
            Assert.AreEqual("", s.laneKeys2[0]);
            Assert.AreEqual("A", s.laneKeys2[1]);
        }

        [Test]
        public void SetSecondKey_OtherLanesFirstKey_SwapsWhenSecondKeyExists()
        {
            var s = new GameSettings();
            s.SetLaneKey(0, 1, "A");
            Assert.IsTrue(s.SetLaneKey(0, 1, "D"));
            Assert.AreEqual("D", s.laneKeys2[0]);
            Assert.AreEqual("A", s.laneKeys[1]);
        }

        [Test]
        public void SetSecondKey_OtherLanesFirstKey_RefusedWhenItWouldLeaveFirstKeyEmpty()
        {
            var s = new GameSettings();
            Assert.IsFalse(s.SetLaneKey(0, 1, "D"));
            CollectionAssert.AreEqual(GameSettings.DefaultLaneKeys, s.laneKeys);
            Assert.AreEqual("", s.laneKeys2[0]);
        }

        [Test]
        public void SetFirstKey_UsedAsSecondKey_Swaps()
        {
            var s = new GameSettings();
            s.SetLaneKey(1, 1, "A");
            s.SetLaneKey(0, "A");
            Assert.AreEqual("A", s.laneKeys[0]);
            Assert.AreEqual("S", s.laneKeys2[1]);
        }

        [Test]
        public void ClearSecondKey_RemovesIt()
        {
            var s = new GameSettings();
            s.SetLaneKey(2, 1, "A");
            s.ClearSecondKey(2);
            Assert.AreEqual("", s.laneKeys2[2]);
        }

        [Test]
        public void Sanitize_SecondKeysWrongLength_BecomeNone()
        {
            var s = new GameSettings { laneKeys2 = new[] { "A" } };
            s.Sanitize();
            CollectionAssert.AreEqual(new[] { "", "", "", "", "", "" }, s.laneKeys2);
        }

        [Test]
        public void Sanitize_SecondKeysOverlapping_AreRemoved()
        {
            // D はレーン 2 のキー 1、A は 2 回使われている
            var s = new GameSettings { laneKeys2 = new[] { "D", "A", "A", null, "", "Space" } };
            s.Sanitize();
            CollectionAssert.AreEqual(new[] { "", "A", "", "", "", "Space" }, s.laneKeys2);
        }

        [Test]
        public void Sanitize_OldSaveWithoutSecondKeys_Works()
        {
            var s = new GameSettings { laneKeys2 = null };
            s.Sanitize();
            Assert.AreEqual(6, s.laneKeys2.Length);
        }

        [Test]
        public void Clone_DoesNotShareSecondKeys()
        {
            var s = new GameSettings();
            var copy = s.Clone();
            copy.SetLaneKey(0, 1, "A");
            Assert.AreEqual("", s.laneKeys2[0]);
        }

        // ---- クリックの代わりのキー ----

        [Test]
        public void ClickKey_DefaultIsNone()
        {
            Assert.AreEqual("", new GameSettings().clickKey);
        }

        [Test]
        public void SetClickKey_FreeKey_IsSet()
        {
            var s = new GameSettings();
            Assert.IsTrue(s.SetClickKey("Space"));
            Assert.AreEqual("Space", s.clickKey);
        }

        [Test]
        public void SetClickKey_LaneKey_IsRefused()
        {
            var s = new GameSettings();
            s.SetLaneKey(0, 1, "A");
            Assert.IsFalse(s.SetClickKey("S"));
            Assert.IsFalse(s.SetClickKey("A"));
            Assert.AreEqual("", s.clickKey);
        }

        [Test]
        public void SetLaneKey_ToClickKey_RemovesClickKey()
        {
            var s = new GameSettings();
            s.SetClickKey("Space");
            s.SetLaneKey(0, 1, "Space");
            Assert.AreEqual("Space", s.laneKeys2[0]);
            Assert.AreEqual("", s.clickKey);
        }

        [Test]
        public void Sanitize_ClickKeyUsedByLane_IsRemoved()
        {
            var s = new GameSettings { clickKey = "J" };
            s.Sanitize();
            Assert.AreEqual("", s.clickKey);
        }

        [Test]
        public void Sanitize_NullClickKey_BecomesNone()
        {
            var s = new GameSettings { clickKey = null };
            s.Sanitize();
            Assert.AreEqual("", s.clickKey);
        }

        // ---- クリックの代わりのキー 2 つ目 ----

        [Test]
        public void ClickKey2_DefaultIsNone()
        {
            Assert.AreEqual("", new GameSettings().clickKey2);
        }

        [Test]
        public void Slider_DefaultIsOff()
        {
            var s = new GameSettings();
            Assert.IsFalse(s.sliderEnabled);
            Assert.IsFalse(s.sliderInvert);
        }

        [Test]
        public void SetClickKey_Slot1_IsSet()
        {
            var s = new GameSettings();
            Assert.IsTrue(s.SetClickKey(0, "V"));
            Assert.IsTrue(s.SetClickKey(1, "N"));
            Assert.AreEqual("V", s.clickKey);
            Assert.AreEqual("N", s.clickKey2);
            CollectionAssert.AreEqual(new[] { "V", "N" }, s.ClickKeys());
        }

        [Test]
        public void SetClickKey_SameAsOtherSlot_Swaps()
        {
            var s = new GameSettings();
            s.SetClickKey(0, "V");
            s.SetClickKey(1, "N");
            Assert.IsTrue(s.SetClickKey(1, "V"));
            Assert.AreEqual("N", s.clickKey);
            Assert.AreEqual("V", s.clickKey2);
        }

        [Test]
        public void SetClickKey_Slot1_LaneKey_IsRefused()
        {
            var s = new GameSettings();
            Assert.IsFalse(s.SetClickKey(1, "K"));
            Assert.AreEqual("", s.clickKey2);
        }

        [Test]
        public void SetLaneKey_ToClickKey2_RemovesClickKey2()
        {
            var s = new GameSettings();
            s.SetClickKey(1, "N");
            s.SetLaneKey(5, 1, "N");
            Assert.AreEqual("", s.clickKey2);
        }

        [Test]
        public void Sanitize_ClickKey2_UsedByLaneOrDuplicate_IsRemoved()
        {
            var s = new GameSettings { clickKey2 = "S" };
            s.Sanitize();
            Assert.AreEqual("", s.clickKey2);

            s = new GameSettings { clickKey = "V", clickKey2 = "V" };
            s.Sanitize();
            Assert.AreEqual("V", s.clickKey);
            Assert.AreEqual("", s.clickKey2);

            s = new GameSettings { clickKey2 = null };
            s.Sanitize();
            Assert.AreEqual("", s.clickKey2);
        }
    }
}
