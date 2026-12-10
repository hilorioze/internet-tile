package com.hilorioze.internettile;

import android.util.Log;

import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.Collection;

import io.github.libxposed.api.XposedModule;

// android 17 builds systemui with `com.android.systemui.qs_split_internet_tile_rw` folded into a constant; undo both of its effects
public class InternetTile extends XposedModule {
    private static final String TAG = "InternetTile";

    @Override
    public void onPackageReady(PackageReadyParam param) {
        if (!param.isFirstPackage() || !param.getPackageName().equals("com.android.systemui")) return;

        ClassLoader classLoader = param.getClassLoader();

        Class<?> migration;
        try {
            migration = classLoader.loadClass("com.android.systemui.qs.pipeline.shared.InternetTileMigration");
        } catch (ClassNotFoundException e) {
            // a systemui context created without `CONTEXT_INCLUDE_CODE` is reported ready again with a classloader that has no dex
            return;
        }

        try {
            keepTileList(migration);

            makeInternetTileAvailable(classLoader);
        } catch (ReflectiveOperationException e) {
            log(Log.ERROR, TAG, "hook failed", e);
        }
    }

    // every tile list read rewrites `internet` to `wifi`; keep the list as stored
    private void keepTileList(Class<?> migration) throws NoSuchMethodException {
        Method migrateInternetTile = migration.getDeclaredMethod("migrateInternetTileInternal", Collection.class);

        hook(migrateInternetTile).intercept(chain -> new ArrayList<>((Collection<?>) chain.getArg(0)));
    }

    // `InternetTileNewImpl.isAvailable` returns false while the split is on
    private void makeInternetTileAvailable(ClassLoader classLoader) throws ReflectiveOperationException {
        Class<?> internetTile = classLoader.loadClass("com.android.systemui.qs.tiles.InternetTileNewImpl");

        // r8 may merge the override into `QSTileImpl.isAvailable` behind an `instanceof` check
        Method isAvailable = internetTile.getMethod("isAvailable");

        hook(isAvailable).intercept(chain -> {
            if (internetTile.isInstance(chain.getThisObject())) return true;

            return chain.proceed();
        });
    }
}
