;
; JSON.ahk 0.4.3 for AutoHotkey v1.1
; Compatible with ANSI and Unicode AutoHotkey v1.1
;

class JSON
{
    class _Load
    {
        Call(ByRef text, reviver:="")
        {
            this.rev := IsObject(reviver) ? reviver : false
            this.keys := this.rev ? [] : false
            return this.Parse(text)
        }

        Parse(ByRef text)
        {
            static q := Chr(34)
            pos := 1
            len := StrLen(text)

            ; Skip BOM
            if (SubStr(text, 1, 1) = Chr(0xFEFF))
                pos++

            while (pos <= len)
            {
                ch := SubStr(text, pos, 1)
                if (ch = " " || ch = "`t" || ch = "`n" || ch = "`r")
                {
                    pos++
                    continue
                }
                break
            }

            if (pos > len)
                return ""

            val := this.ParseValue(text, pos)
            return val
        }

        ParseValue(ByRef text, ByRef pos)
        {
            static q := Chr(34)
            this.SkipWhitespace(text, pos)
            ch := SubStr(text, pos, 1)

            if (ch = "{")
                return this.ParseObject(text, pos)
            else if (ch = "[")
                return this.ParseArray(text, pos)
            else if (ch = q)
                return this.ParseString(text, pos)
            else if (ch = "t" || ch = "f")
                return this.ParseBoolean(text, pos)
            else if (ch = "n")
                return this.ParseNull(text, pos)
            else if (InStr("-0123456789.", ch))
                return this.ParseNumber(text, pos)
            
            return ""
        }

        ParseObject(ByRef text, ByRef pos)
        {
            static q := Chr(34)
            obj := {}
            pos++ ; skip '{'

            loop
            {
                this.SkipWhitespace(text, pos)
                ch := SubStr(text, pos, 1)
                if (ch = "}")
                {
                    pos++
                    return obj
                }
                if (ch != q)
                    return obj

                key := this.ParseString(text, pos)
                this.SkipWhitespace(text, pos)
                if (SubStr(text, pos, 1) != ":")
                    return obj
                pos++ ; skip ':'

                val := this.ParseValue(text, pos)
                obj[key] := val

                this.SkipWhitespace(text, pos)
                ch := SubStr(text, pos, 1)
                if (ch = ",")
                    pos++
                else if (ch = "}")
                {
                    pos++
                    return obj
                }
                else
                    return obj
            }
        }

        ParseArray(ByRef text, ByRef pos)
        {
            arr := []
            pos++ ; skip '['

            loop
            {
                this.SkipWhitespace(text, pos)
                ch := SubStr(text, pos, 1)
                if (ch = "]")
                {
                    pos++
                    return arr
                }

                val := this.ParseValue(text, pos)
                arr.Push(val)

                this.SkipWhitespace(text, pos)
                ch := SubStr(text, pos, 1)
                if (ch = ",")
                    pos++
                else if (ch = "]")
                {
                    pos++
                    return arr
                }
                else
                    return arr
            }
        }

        ParseString(ByRef text, ByRef pos)
        {
            static q := Chr(34)
            pos++ ; skip opening quote
            str := ""
            len := StrLen(text)

            while (pos <= len)
            {
                ch := SubStr(text, pos, 1)
                if (ch = q)
                {
                    pos++
                    return str
                }
                else if (ch = "\")
                {
                    pos++
                    esc := SubStr(text, pos, 1)
                    if (esc = q)
                        str .= q
                    else if (esc = "\")
                        str .= "\"
                    else if (esc = "/")
                        str .= "/"
                    else if (esc = "b")
                        str .= "`b"
                    else if (esc = "f")
                        str .= "`f"
                    else if (esc = "n")
                        str .= "`n"
                    else if (esc = "r")
                        str .= "`r"
                    else if (esc = "t")
                        str .= "`t"
                    else if (esc = "u")
                    {
                        hex := SubStr(text, pos + 1, 4)
                        pos += 4
                        str .= Chr("0x" . hex)
                    }
                    pos++
                }
                else
                {
                    str .= ch
                    pos++
                }
            }
            return str
        }

        ParseNumber(ByRef text, ByRef pos)
        {
            numStr := ""
            len := StrLen(text)
            while (pos <= len)
            {
                ch := SubStr(text, pos, 1)
                if (InStr("-+0123456789.eE", ch))
                {
                    numStr .= ch
                    pos++
                }
                else
                    break
            }
            return numStr + 0
        }

        ParseBoolean(ByRef text, ByRef pos)
        {
            if (SubStr(text, pos, 4) = "true")
            {
                pos += 4
                return true
            }
            else if (SubStr(text, pos, 5) = "false")
            {
                pos += 5
                return false
            }
            return ""
        }

        ParseNull(ByRef text, ByRef pos)
        {
            if (SubStr(text, pos, 4) = "null")
            {
                pos += 4
                return ""
            }
            return ""
        }

        SkipWhitespace(ByRef text, ByRef pos)
        {
            len := StrLen(text)
            while (pos <= len)
            {
                ch := SubStr(text, pos, 1)
                if (ch = " " || ch = "`t" || ch = "`n" || ch = "`r")
                    pos++
                else
                    break
            }
        }
    }

    class _Dump
    {
        Call(obj, indent:="")
        {
            return this.Stringify(obj, indent, "")
        }

        Stringify(obj, indent:="", currentIndent:="")
        {
            static q := Chr(34)
            if !IsObject(obj)
            {
                if (obj = "")
                    return q . q
                ; Check if numeric
                if obj is number
                    return obj
                ; Escape string
                str := StrReplace(obj, "\", "\\")
                str := StrReplace(str, q, "\" . q)
                str := StrReplace(str, "`r", "\r")
                str := StrReplace(str, "`n", "\n")
                str := StrReplace(str, "`t", "\t")
                return q . str . q
            }

            isArr := true
            len := 0
            for k, v in obj
            {
                len++
                if (k != len)
                {
                    isArr := false
                    break
                }
            }

            nextIndent := (indent != "") ? currentIndent . indent : ""
            nl := (indent != "") ? "`n" : ""
            sp := (indent != "") ? " " : ""

            if (isArr)
            {
                res := "["
                for idx, val in obj
                {
                    if (idx > 1)
                        res .= ","
                    res .= nl . nextIndent . this.Stringify(val, indent, nextIndent)
                }
                res .= (len > 0 ? nl . currentIndent : "") . "]"
                return res
            }
            else
            {
                res := "{"
                count := 0
                for k, val in obj
                {
                    count++
                    if (count > 1)
                        res .= ","
                    escapedKey := StrReplace(k, "\", "\\")
                    escapedKey := StrReplace(escapedKey, q, "\" . q)
                    res .= nl . nextIndent . q . escapedKey . q . ":" . sp . this.Stringify(val, indent, nextIndent)
                }
                res .= (count > 0 ? nl . currentIndent : "") . "}"
                return res
            }
        }
    }

    class Functor
    {
        __Call(method, ByRef arg1:="", ByRef arg2:="", ByRef arg3:="")
        {
            return this.Call(arg1, arg2, arg3)
        }
    }

    Load(ByRef text)
    {
        fn := new JSON._Load()
        return fn.Call(text)
    }

    Dump(obj, indent:="")
    {
        fn := new JSON._Dump()
        return fn.Call(obj, indent)
    }
}
