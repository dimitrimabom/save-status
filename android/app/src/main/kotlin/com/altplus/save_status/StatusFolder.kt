package com.altplus.save_status

import android.content.ContentResolver
import android.net.Uri
import android.provider.DocumentsContract

/** Reads a `.Statuses` folder the user gave access to. Used by the app and the background scan. */
object StatusFolder {
    /** `null` when the folder can no longer be read. */
    fun list(contentResolver: ContentResolver, tree: Uri): List<Map<String, Any?>>? {
        val treeId = DocumentsContract.getTreeDocumentId(tree)
        val children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, treeId)
        val out = ArrayList<Map<String, Any?>>()
        val cursor = try {
            contentResolver.query(
                children,
                arrayOf(
                    DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                    DocumentsContract.Document.COLUMN_DISPLAY_NAME,
                    DocumentsContract.Document.COLUMN_MIME_TYPE,
                    DocumentsContract.Document.COLUMN_SIZE,
                    DocumentsContract.Document.COLUMN_LAST_MODIFIED,
                ),
                null, null, null
            )
        } catch (_: Exception) {
            null
        } ?: return null
        cursor.use {
            while (it.moveToNext()) {
                val mime = it.getString(2) ?: continue
                if (!mime.startsWith("image/") && !mime.startsWith("video/")) continue
                val name = it.getString(1) ?: continue
                if (name.startsWith(".nomedia")) continue
                out.add(
                    mapOf(
                        "uri" to DocumentsContract.buildDocumentUriUsingTree(
                            tree, it.getString(0)
                        ).toString(),
                        "name" to name,
                        "mime" to mime,
                        "size" to it.getLong(3),
                        "modified" to it.getLong(4),
                    )
                )
            }
        }
        return out
    }
}
