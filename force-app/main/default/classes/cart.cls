public class cart {
    public cart__c cart{get; set;}
    public Contact customer {get; set;}
    public boolean custadd {get; set;}
    public String errormsg {get; set;}
    public Boolean overwrite {get; set;}
    CartItem__c citem;
    public List<CartItem__c> cartIms {get;set;}
    public decimal totalPrice {get;set;}
    public decimal budgetAvail {get;set;}
    public String sit {
        get;
        set {
            sit = value;
        }
    }
    public Budget__c budget {get; set;}
    public String cartid{get;set;}
    
    public cart(apexpages.standardcontroller stdCon){
        cart = new cart__c();
        cart.Status__c='Draft';
        cart.kam__c=UserInfo.getUserId() ;
        custadd=false;
        budget= getCurrentBudget(cart.kam__c);
        customer=new Contact();
        overwrite=false;
        errormsg='';
        cartid= stdCon.getId();
        if(cartid!=null)
        {
            if (budget==null)
                errormsg='You do not have an active budget!';
            cartIms =[SELECT id, item__c, cart__c, Item__r.image__c,Item__r.model_number__c,Item__r.name, Item__r.price__c, quantity__c FROM CartItem__c where cart__c =:cartId];
			totalprice=getTotal(cartIms);
            budgetAvail=getBudgetAvail();
        }

    }
    
    
  public PageReference saveCart()
    {
        if(budget==null)
        {
            errormsg='You do not have an active budget!';
            return null;
        }
        else if(cart.Shipping_Address__c==null)
        {
            errormsg='Please Select Shipping Address!';
            return null;
        }
        
        
        insert cart;
        if(overwrite==true)
            update customer;
        PageReference pageRef = new PageReference('/apex/ProductCatalogue?id='+cart.id);
        pageRef.setRedirect(true);
        return pageref;
    }
    
    public void addToCart()
    {      
       // String cartid=ApexPages.currentPage().getParameters().get('id');
        List<CartItem__c> ci  = [Select id,  Item__c, Item__r.availableQty__c, Cart__c, Quantity__c from CartItem__c where Cart__c =:cartid and Item__c =:sit];
        
        if (ci.size() > 0)
        {
            citem=ci.get(0);
            if(citem.Quantity__c+1 < citem.item__r.availableQty__c)
                {
                    citem.Cart__c=cartid;
                    citem.Item__c=sit;
                    citem.Quantity__c=citem.Quantity__c+1;
                    update citem;
                    errormsg='';
                }
            else
            {
                errormsg='The quantity you requested is not available- please update';
            }
            
        }else
        {
            Item__c it= [select availableQty__c from Item__c where ID=: sit];
            if( it.availableQty__c > 0)
                {
                    citem=new CartItem__c();
                    citem.Item__c=sit;
                    citem.Cart__c=cartid;
                    citem.Quantity__c=1;
                    insert citem;
                    System.debug('inserted citem :'+ sit);
                    errormsg='';
                }
            else
            {
                errormsg='The quantity you requested is not available- please update';
            }
           
        }
        cartIms =[SELECT id, item__c,  cart__c, Item__r.image__c,  Item__r.availableQty__c, Item__r.model_number__c,Item__r.name, Item__r.price__c, quantity__c FROM CartItem__c where cart__c =:cartId];

        totalprice=getTotal(cartIms);
        BudgetAvail=getBudgetAvail();
    }
    
     public decimal getTotal(List<CartItem__c> cartItemList)
    {
        decimal total=0.00;
        for(CartItem__c c: cartItemList)
            total=total+ (c.quantity__c*c.item__r.price__c);
        return total;
            
    }
   public decimal getBudgetAvail()
    {
        if(budget.Available__c>0)
        	return budget.Available__c - totalprice; 
        else
            return 0.00 - totalprice;	
    }
    
   public void contactChanged(){
        if(cart.customer__c != null)
        {
            //customer= [Select name, mailingaddress from Contact where Id=: cart.contact__c];
            customer= [Select name, otherstreet, othercity, othercountry, otherPostalCode, otherstate, mailingstreet, mailingcity, mailingcountry, mailingPostalCode, mailingstate from Contact where Id=: cart.customer__c];

            custadd= true;
            System.debug(customer.Name);
        }
        
    }
    
  
    private Budget__c getCurrentBudget(Id kamID){
        List<Budget__c> budgetList = [SELECT Date_assigned__c, Allocated__c, Available__c, Remaining__c, Used__c, Total__c,
                                      Key_Account_Manager__r.Name, Key_Account_Manager__c
                                      FROM Budget__c
                                      WHERE Key_Account_Manager__c = :kamID
                                      ORDER BY Date_assigned__c DESC];
        if (budgetList.isEmpty()){
            
            return null;
        } else {
            return budgetList.get(0);   
        }                             
    }
}