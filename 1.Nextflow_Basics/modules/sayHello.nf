process sayHello {

    input:
    val greeting

    output:
    path "${greeting}.txt"

    script:
    """
    echo '${greeting}' > '${greeting}.txt'
    """
}
