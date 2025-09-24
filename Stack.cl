
---

# stack.cl

```cool
class Stack {
    elements : List;
    
    init() : Stack {
        {
            elements <- new List.cons(nil, nil);
            self;
        }
    };
    
    push(item : Object) : Stack {
        {
            elements <- new List.cons(item, elements);
            self;
        }
    };
    
    pop() : Object {
        if elements.isNil() then
            abort()
        else
            let top : Object <- elements.head(),
                rest : List <- elements.tail()
            in {
                elements <- rest;
                top;
            }
        fi
    };
    
    peek() : Object {
        if elements.isNil() then
            abort()
        else
            elements.head()
        fi
    };
    
    isEmpty() : Bool {
        elements.isNil()
    };
    
    print() : Object {
        {
            out_string("Stack: [");
            printHelper(elements);
            out_string("]\n");
            self;
        }
    };
    
    printHelper(lst : List) : Object {
        if lst.isNil() then
            out_string("")
        else
            let head : Object <- lst.head(),
                tail : List <- lst.tail()
            in {
                case head of
                    s : String => out_string(s);
                    i : Int => out_int(i);
                    b : Bool => 
                        if b then out_string("true") else out_string("false") fi;
                    o : Object => out_string(o.type_name());
                esac;
                
                if not tail.isNil() then
                    out_string(", ")
                else
                    out_string("")
                fi;
                
                printHelper(tail);
            }
        fi
    };
};

class Main {
    main() : Object {
        let stack : Stack <- new Stack.init()
        in {
            out_string("栈是否为空: ");
            if stack.isEmpty() then
                out_string("true\n")
            else
                out_string("false\n")
            fi;
            
            out_string("压入元素: 10, 20, 30\n");
            stack.push("10");
            stack.push("20");
            stack.push("30");
            
            stack.print();
            
            out_string("栈顶元素: ");
            case stack.peek() of
                s : String => out_string(s);
            esac;
            out_string("\n");
            
            out_string("弹出元素: ");
            case stack.pop() of
                s : String => out_string(s);
            esac;
            out_string("\n");
            
            out_string("弹出后的栈: ");
            stack.print();
            
            out_string("继续弹出两个元素\n");
            stack.pop();
            stack.pop();
            
            out_string("栈是否为空: ");
            if stack.isEmpty() then
                out_string("true\n")
            else
                out_string("false\n")
            fi;
            
            self;
        }
    };
};
