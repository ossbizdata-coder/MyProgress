package com.myprogress.student.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

private val MyProgressColors = lightColorScheme(
    primary = Color(0xFF6658D3),
    onPrimary = Color.White,
    secondary = Color(0xFFFFB84D),
    tertiary = Color(0xFF26A69A),
    background = Color(0xFFF8F7FC),
    surface = Color.White,
)

@Composable
fun MyProgressTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = MyProgressColors, content = content)
}
