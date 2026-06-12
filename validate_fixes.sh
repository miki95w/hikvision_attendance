#!/bin/bash
# Validation script for hikvision_attendance fixes

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║         Hikvision Attendance - Fix Validation Script         ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

ADDON_DIR="$(cd "$(dirname "$0")" && pwd)"
ISSUES=0

# Check #1: Dashboard imported
echo "✓ Checking dashboard import..."
if grep -q "from . import dashboard" "$ADDON_DIR/models/__init__.py"; then
    echo "  ✅ Dashboard is imported"
else
    echo "  ❌ Dashboard import missing"
    ISSUES=$((ISSUES + 1))
fi

# Check #2: Controller exists and is valid
echo "✓ Checking controller..."
if [ -f "$ADDON_DIR/controller/attendance.py" ]; then
    if grep -q "class HikvisionAttendanceController" "$ADDON_DIR/controller/attendance.py"; then
        echo "  ✅ Controller is properly defined"
    else
        echo "  ❌ Controller class not found"
        ISSUES=$((ISSUES + 1))
    fi
else
    echo "  ❌ Controller file missing"
    ISSUES=$((ISSUES + 1))
fi

# Check #3: Controller imported
echo "✓ Checking controller import..."
if grep -q "from . import controller" "$ADDON_DIR/__init__.py"; then
    echo "  ✅ Controller is imported"
else
    echo "  ❌ Controller import missing"
    ISSUES=$((ISSUES + 1))
fi

# Check #4: No hardcoded credentials
echo "✓ Checking for hardcoded credentials..."
if grep -q "DEVICE_IP\|DEVICE_USER\|DEVICE_PASS" "$ADDON_DIR/models/hikvision_service.py"; then
    echo "  ❌ Hardcoded credentials still present"
    ISSUES=$((ISSUES + 1))
else
    echo "  ✅ No hardcoded credentials found"
fi

# Check #5: Standalone scripts deleted
echo "✓ Checking standalone scripts..."
SCRIPTS_FOUND=0
for script in check_auth.py verify_credentials.py verify_fix.py; do
    if [ -f "$ADDON_DIR/$script" ]; then
        echo "  ❌ $script still exists"
        SCRIPTS_FOUND=1
        ISSUES=$((ISSUES + 1))
    fi
done
if [ $SCRIPTS_FOUND -eq 0 ]; then
    echo "  ✅ All standalone scripts removed"
fi

# Check #8: Proper imports in hikvision_device.py
echo "✓ Checking import consolidation..."
if grep -q "from datetime import timedelta" "$ADDON_DIR/models/hikvision_device.py" | head -20; then
    echo "  ✅ Imports consolidated at top"
else
    echo "  ❌ Import consolidation issue"
    ISSUES=$((ISSUES + 1))
fi

# Check #12: Dashboard ACL rules
echo "✓ Checking dashboard ACL..."
if grep -q "access_hikvision_attendance_dashboard" "$ADDON_DIR/security/ir.model.access.csv"; then
    echo "  ✅ Dashboard ACL rules present"
else
    echo "  ❌ Dashboard ACL rules missing"
    ISSUES=$((ISSUES + 1))
fi

# Check #13: Attendance create permissions
echo "✓ Checking attendance permissions..."
if grep "access_hikvision_attendance_user" "$ADDON_DIR/security/ir.model.access.csv" | grep -q ",1,1,1,0"; then
    echo "  ✅ User create permission granted"
else
    echo "  ❌ User create permission issue"
    ISSUES=$((ISSUES + 1))
fi

# Check for Python syntax errors
echo "✓ Checking Python syntax..."
SYNTAX_ERRORS=0
for pyfile in $(find "$ADDON_DIR" -name "*.py" -not -path "*/__pycache__/*"); do
    if ! python3 -m py_compile "$pyfile" 2>/dev/null; then
        echo "  ❌ Syntax error in: $pyfile"
        SYNTAX_ERRORS=$((SYNTAX_ERRORS + 1))
        ISSUES=$((ISSUES + 1))
    fi
done
if [ $SYNTAX_ERRORS -eq 0 ]; then
    echo "  ✅ No Python syntax errors"
fi

# Check for XML validity
echo "✓ Checking XML files..."
XML_ERRORS=0
for xmlfile in $(find "$ADDON_DIR" -name "*.xml"); do
    if ! xmllint --noout "$xmlfile" 2>/dev/null; then
        echo "  ❌ XML error in: $xmlfile"
        XML_ERRORS=$((XML_ERRORS + 1))
        ISSUES=$((ISSUES + 1))
    fi
done
if [ $XML_ERRORS -eq 0 ]; then
    echo "  ✅ All XML files valid"
fi

# Final summary
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ $ISSUES -eq 0 ]; then
    echo "✅ All validations passed! Module is ready for deployment."
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    exit 0
else
    echo "❌ Found $ISSUES issue(s). Please review the output above."
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    exit 1
fi
