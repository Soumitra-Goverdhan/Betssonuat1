public class cartItems {
    public Cart__c c{get; set;}
    public Setting__c setting {get;set;}
    
    public Id recordId {get; set;}
    public List<CartItem__c> cartItems {get;set;}
    public decimal totalPrice {get;set;}
    public decimal budgetAvail {get;set;}
    public String errormsg {get; set;}
    public String citem{
        get;
        set {
            citem = value;
        }
    }
    public Budget__c budget {get; set;}
    
    public cartItems(apexpages.standardcontroller stdCon)
    {
        this.recordId = stdCon.getId();
        system.debug('ID: '+recordId);
        if(recordId!=null)
        {
            this.c=[SELECT id,kam__c, status__c, kam__r.name, kam__r.email, shipping_address__c,customer__c, customer__r.Name  FROM Cart__c where Id =:recordId];
            System.debug(c.kam__r.email);
            cartItems =[SELECT id, item__c, cart__c, Item__r.AvailableQty__c, Item__r.quantity__c, Item__r.size__c, Item__r.colour__c, Item__r.item_type__c,  Item__r.image__c,Item__r.model_number__c,Item__r.name, Item__r.price__c, quantity__c FROM CartItem__c where cart__c =:recordId];
		 	budget= getCurrentBudget(c.kam__c);
            totalprice=getTotal(cartItems);
            system.debug(budget);
            if(budget==null)
                errormsg='You do not have an active budget!';
            else
           		budgetAvail= budget.Available__c - totalprice;
            setting = [Select orderEmail__c, MerchApproval__c,approvalTreshold__c from Setting__c where name='Main'][0];
        }
    }
    
    
    public decimal getTotal(List<CartItem__c> cartItemList)
    {
        decimal total=0.00;
        for(CartItem__c c: cartItemList)
            total=total+ (c.quantity__c*c.item__r.price__c);
        
        return total;
        
    }
    
    
    public void changeQty(){
        for(CartItem__c i : cartItems){
            if(i.id==citem)
            {
                if(i.quantity__c < i.item__r.availableQty__c)
                {
                    update i;
                    totalprice= getTotal(cartItems);
                    if(budget==null)
                        errormsg='You do not have an active budget!';
                    else
                   	 	budgetAvail= budget.Available__c - totalprice;
                }
                else
                {
                    errormsg='The quantity you requested is not available- please update';
                }
                
            }
        }
    }
    public void removeItem(){
        for(CartItem__c i : cartItems){
            if(i.id==citem)
            {
                delete i;
                cartItems =[SELECT id, item__c, cart__c, Item__r.image__c, Item__r.AvailableQty__c, Item__r.quantity__c, Item__r.model_number__c,Item__r.name, Item__r.price__c, quantity__c FROM CartItem__c where cart__c =:recordId];
                totalprice= getTotal(cartItems);
                if(budget==null)
                    errormsg='You do not have an active budget!';
                else
                    budgetAvail= budget.Available__c - totalprice;
            }
        }
    }
    
    public PageReference createOrder(){
        if(budget!=null && budget.Available__c >= totalPrice)
        {
            c.status__c='Submitted';
            update c;
            MOrder__c newOrder= new MOrder__c();
            newOrder.Customer__c= c.customer__c;
            newOrder.cart__c=c.Id;
            newOrder.KAM__c= c.kam__c;
            newOrder.status__c= 'Pending';
            newOrder.shipping_address__c= c.shipping_address__c;
            newOrder.Total__c= totalPrice;
            newOrder.POnumber__c=budget.po_number__c;
            newOrder.Project_Codes__c=budget.Project_Codes__c;
            insert newOrder;
            
            Id orderId=newOrder.Id;
            for(CartItem__c i : cartItems){
                OrderItem__c oi= new OrderItem__c();
                oi.item__c= i.item__c;
                oi.quantity__c= i.quantity__c;
                oi.Order__c= orderId;
                
                if(i.quantity__c < i.item__r.availableQty__c)
                {
                    i.item__r.availableQty__c=i.item__r.availableQty__c-i.quantity__c;
                    insert oi;
                    update i.item__r;
                }
                else
                {
                    errormsg='You exceeded the available quantity for an item- please update!';
                    List<OrderItem__c> orderitems= [select id from OrderItem__c where Order__c=:orderId];
                    for(OrderItem__c o : orderitems)
                    {
                        i.item__r.availableQty__c=i.item__r.availableQty__c + i.quantity__c;
                        update i.item__r;
                        delete o;
                    }
                    
                    delete newOrder;
                    return null;
                }
                
            }
            budget.Available__c= budget.Available__c - newOrder.Total__c; 
            update budget;
            PageReference pageRef = new ApexPages.StandardController(neworder).view();
            pageRef.setRedirect(true);
            return pageref;            
        }
        else
        {
            errormsg='You do not have enough funds in your budget- Please remove some items!';
            return null;
        }
        
    }
    
    public PageReference createApprovedOrder(){
        this.c=[SELECT id,kam__c, status__c, kam__r.name, kam__r.email, shipping_address__c,customer__c, customer__r.Name  FROM Cart__c where Id =:recordId];
        if(budget!=null && budget.Available__c >= totalPrice)
        {
            MOrder__c newOrder= new MOrder__c();
            newOrder.Customer__c= c.customer__c;
            newOrder.KAM__c= c.kam__c;
            newOrder.status__c= 'Approved';
            newOrder.shipping_address__c= c.shipping_address__c;
            newOrder.Total__c= totalPrice;
            newOrder.POnumber__c=budget.po_number__c;
            newOrder.Project_Codes__c=budget.Project_Codes__c;
            insert newOrder;
            Id orderId=newOrder.Id;
            List<Supplier__c> supplier= [select Id,name,email__c,GDPR_Approved__c from supplier__c ];
            System.debug(supplier.size());
            for(Supplier__c supp : supplier)
            {
                System.debug('hello');
                Boolean sendEmail=false;
                string body= 'Hi,\n\nThe following order is to be processed on behalf of Betsson Group: \n\n';
                body+='Customer: '	+c.customer__r.Name 			+'\n\n';
                body+='Address: ' 	+newOrder.shipping_address__c	+'\n\n';
                body+='Order: \n\n';
                List<CartItem__c> cartItems =[SELECT id, item__c, cart__c, Item__r.AvailableQty__c, Item__r.supplier__c, Item__r.quantity__c, Item__r.size__c, Item__r.colour__c, Item__r.item_type__r.name,  Item__r.image__c,Item__r.model_number__c,Item__r.name, Item__r.price__c, quantity__c FROM CartItem__c where cart__c =:recordId and item__r.supplier__c=:supp.id];
                system.debug(cartItems);
                for (CartItem__c i : cartItems)
                {
                    OrderItem__c oi= new OrderItem__c();
                    oi.item__c= i.item__c;
                    oi.quantity__c= i.quantity__c;
                    oi.Order__c= orderId;
                    
            
                    
                    sendEmail=true;
                    if(i.quantity__c <= i.item__r.availableQty__c)
                    {
                        i.item__r.availableQty__c=i.item__r.availableQty__c-i.quantity__c;
                        i.item__r.quantity__c = i.item__r.quantity__c - i.Quantity__c;
                        insert oi;
                        body+='Model Number: ' 	+ i.Item__r.model_number__c	+'\n';
                        body+='Description: '	+ i.Item__r.name			+'\n';
                        
                        if(i.Item__r.item_type__r.name=='Clothing')
                        {
                            body+='Size: '	+ i.Item__r.size__c			+'\n';
                            body+='Colour: '+ i.Item__r.colour__c			+'\n';
                        }
                        body+='Quantity: '  	+ oi.quantity__c			+'\n\n';
                        update i.item__r;
                    }
                    else
                    {
                        errormsg='You exceeded the available quantity for an item- please update!';
                        List<OrderItem__c> orderitems= [select id from OrderItem__c where Order__c=:orderId];
                        for(OrderItem__c o : orderitems)
                        {
                            i.item__r.availableQty__c=i.item__r.availableQty__c + i.quantity__c;
                            update i.item__r;
                            delete o;
                        }
                        
                        delete newOrder;
                        return null;
                    }
                }      
                
                if(sendEmail==true)
                {
                    String[] add=setting.orderEmail__c.split(',');
                    body+='Thanks and Regards,\nBetsson Group. \n\nFor further information, kindly contact '+setting.orderEmail__c;
                    Messaging.SingleEmailMessage ordmail = new Messaging.SingleEmailMessage();
                    if(supp.GDPR_Approved__c == true)
                    {
                        add.add(supp.email__c);
                        ordmail.toAddresses = add;
                    }
                    else{
                        ordmail.toAddresses = add;
                    }
                    System.debug(c.kam__r.email);
                    ordmail.ccAddresses=new String[] {c.kam__r.email};
                        System.debug(c);
                        ordmail.setSenderDisplayName('Salesforce Notification');
                    ordmail.setSaveAsActivity(false);
                    ordmail.setSubject('New Merchandising Order');
                    ordmail.setPlainTextBody(body);
                    
                    Messaging.SingleEmailMessage[] ordmessages =   new List<Messaging.SingleEmailMessage> {ordmail};
                        Messaging.SendEmailResult[] ordresults = Messaging.sendEmail(ordmessages);
                    
                    if (ordresults[0].success) {
                        System.debug('The email was sent successfully.');
                    } else {
                        System.debug('The email failed to send: ' + ordresults[0].errors[0].message);
                    }
                    
                }
                
                        
            }
            budget.Available__c= budget.Available__c - newOrder.Total__c; 
                budget.Remaining__c = budget.Remaining__c - newOrder.Total__c;
                budget.Used__c = budget.Used__c + newOrder.Total__c;
                update budget;
                PageReference pageRef = new ApexPages.StandardController(neworder).view();
                pageRef.setRedirect(true);
                return pageref;    
        }else
            {
                errormsg='You do not have enough funds in your budget- Please remove some items!';
                return null;
            }
            
        }
        
        public Budget__c getCurrentBudget(Id kamID){
            List<Budget__c> budgetList = [SELECT po_number__c, project_codes__c, Date_assigned__c, Allocated__c, Available__c, Remaining__c, Used__c, Total__c,
                                          Key_Account_Manager__r.Name, Key_Account_Manager__c
                                          FROM Budget__c
                                          WHERE Key_Account_Manager__c = :kamID
                                          ORDER BY Date_assigned__c DESC];
            if (budgetList.isEmpty()){
                errormsg='You do not have an active budget!';
                return null;
            } else {
                return budgetList.get(0);   
            }                             
        }
        
    }