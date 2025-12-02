def remove_duplicates(s):
    result = ""
    for char in s:
        if char not in result:  
            result += char
    return result

# Example
print(remove_duplicates("aabbccddeeff"))   # abcdef
print(remove_duplicates("programming"))    # progamin
print(remove_duplicates("hello world"))    # helo wrd
