@isTest
public class cartItemsTest {
    
    public static User createUser(String alias, String FirstName, String lastName, String email,String DeveloperName, String username){
        
        Profile p = [Select Id from Profile where Name=:'System Administrator'];
        UserRole r = new UserRole(DeveloperName = DeveloperName, Name = 'MyCustomRole');
		insert r;
        
        User u = new User(UserRoleId = r.Id, Alias = alias, Email=email,EmailEncodingKey='UTF-8',FirstName = FirstName, LastName=lastName, LanguageLocaleKey='en_US', LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', UserName=username);
        insert u;
        return u;
    }
    
    public static Contact createContact(String lastName, String RecordTypeID, Country__c country, Brand__c brand, String valueSegment, Account a){
        
        Contact c = new Contact(LastName = lastName, Country__c = country.ID, Brand_Name__c = brand.ID, Value_Segment__c = valueSegment, RecordTypeId = RecordTypeID, AccountId = a.ID, Accept_Personal_Contact__c = 'No' );
        
        insert c;
        return c;
    }
    
    public static Account createAccount(String name, String RecordTypeID){
        
        Account a = new Account(Name = name, RecordTypeId = RecordTypeID);
        
        insert a;
        return a;
    }
    
    public static Country__c createCountry(String countryName){
        
        Country__c c = new Country__c(Name =countryName);
        
		insert c;
		return c;        
    }
    
    public static Brand__c createBrand(String brandName){
        
        Brand__c b = new Brand__c(Name =brandName);
        
		insert b;
		return b;        
    }
    
    public static Cart__c createCart(Contact cont, User u, String shippingAddress, String status){
        
        cart__c c=new cart__c(Customer__c=cont.ID,KAM__c=u.ID, shipping_address__c=shippingAddress, status__c=status);
        
        insert c;
        return c;
    }
    
    public static Supplier__c createSupplier(String email, String name){
        
        Supplier__c s = new Supplier__c(Email__c=email, GDPR_Approved__c=true, Name=name);
        
        insert s;
        return s;
    }
    
    public static Item_Type__c createItemType(String name){
        
        Item_Type__c t= new Item_Type__c(Name=name);
        
		insert t;
        return t;        
    }
    
    public static Item__c createItem(Integer availableqty, Supplier__c s, Country__c c, String name, Integer quantity, Boolean active, String modelNumber, Decimal price, Brand__c b, Item_Type__c it,Integer minimumLevel ){
        
		Item__c item= new Item__c(AvailableQty__c = availableqty, Supplier__c=s.Id, country__c=c.id, Name=name, quantity__c=quantity, Active__c=true, Model_number__c=modelNumber, price__c=price, brand__c=b.ID,Item_Type__c=it.Id,Minimum_Level__c=minimumLevel);
		insert item;  
        
        return item;
    }
    
    public static Setting__c createSetting(String name, Boolean merchApproval, Boolean giftApproval, Decimal approvalTreshold, String orderEmail, String minOrderEmail, Decimal kamBudget, String updateStockLevels){
        
        Setting__c s = new Setting__c(Name=name, MerchApproval__c = merchApproval, GiftApproval__c = giftApproval, approvalTreshold__c = approvalTreshold, orderEmail__c = orderEmail,  minOrderEmail__c = minOrderEmail, kambudget__c = kamBudget, update_stock_Levels__c = updateStockLevels);
        insert s;
        
        return s;
    }
    
    public static Budget__c createBudget(Decimal allocated, Decimal available, User KAM, Decimal openingBudget, String PONumber, String projectCodes, Decimal Remaining, Decimal used, date assigned){
        
        Budget__c b= new Budget__c(Allocated__c=allocated, Available__c=available, Key_Account_Manager__c=KAM.ID ,Opening_Budget__c=openingBudget,PO_Number__c=PONumber,Project_Codes__c=projectCodes,Remaining__c=Remaining,Used__c=used,Date_assigned__c= assigned);
		insert b;
        
        return b;
    }
  
    public static  CartItem__c createCartItem(item__c i, Integer quantity, cart__c c){
        CartItem__c ci = new CartItem__c(item__c = i.ID, quantity__c = quantity, cart__c = c.id);
        insert ci;
        
        return ci;
    }
    
    
    @isTest
    public static void validatecartItems()
    {
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        User kellyUser = createUser('Kste', 'Kelly', 'Steer', 'kelly.steer@imovo.com.mt', 'MyCustomRole1', 'kelly.steer.testclass@imovo.com.mt');
        
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        
        System.runAs(dylanUSer){
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
        	Setting__c setting = createSetting('Main', true, true, 30, 'dylan.agius@betssongroup.com', 'dylan.agius@betssongroup.com', 20, 'dylan.agius@betssongroup.com');
            Budget__c bud = createBudget(100.0,100.0,dylanUser, 10.0,'dsad','fsdfds',100.0,10.0,Date.today());
        }
        
        System.runAs(kellyUser){
            
        	Budget__c bud2 = createBudget(100.0,100.0,kellyUser, 10.0,'dsad','fsdfds',100.0,10.0,Date.today());
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact cont = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP',a);
            
            cart__c c = createCart(cont,dylanUser, 'fsdfs','Draft');
            Supplier__c s = createSupplier('dylan.agius@betssongroup.com','Dylan');
            Item_Type__c t = createItemType('test');
            Item__c item = createItem(2,s, countryMalta, 'test', 2, true, 'qq', 5.5, brandRaceBets,t,5);
            Item__c item2 = createItem(1,s, countryMalta, 'test', 1, true, 'qq2', 5.5, brandRaceBets,t,5);
            
            /*Setting__c setting = new Setting__c(Name='Main', MerchApproval__c=true, GiftApproval__c=true, approvalTreshold__c=30,orderEmail__c='kelly.steer@imovo.com.mt',minOrderEmail__c='kelly.steer@imovo.com.mt',kambudget__c=20,update_stock_Levels__c='kelly.steer@imovo.com.mt');
            insert setting;
              Budget__c bud= new Budget__c(Allocated__c=100, Available__c=100, Key_Account_Manager__c='0051o00000AAB9FAAX',Opening_Budget__c=10,PO_Number__c='dsad',Project_Codes__c='fsdfds',Remaining__c=100,Used__c=10,Date_assigned__c= Date.today());
            insert bud;
            Budget__c bud2= new Budget__c(Allocated__c=100, Available__c=100, Key_Account_Manager__c='00524000007TYghAAG',Opening_Budget__c=10,PO_Number__c='dsad',Project_Codes__c='fsdfds',Remaining__c=100,Used__c=10,Date_assigned__c= Date.today());
            insert bud2;
            cart__c c=new cart__c(Customer__c='0031o00001Yzj42AAB',KAM__c='0051o00000AAB9FAAX', shipping_address__c='fsdfs', status__c='Draft');
            insert c;   
            Item_Type__c t= new Item_Type__c(Name='test');
    insert t;
            Supplier__c s = new Supplier__c(Email__c='kelly.steer@imovo.com.mt', GDPR_Approved__c=true, Name='a'); 
            insert s;
            Item__c item= new Item__c(AvailableQty__c=50 ,Name='test', quantity__c=50, Active__c=true, Model_number__c='qq', price__c=5.50, brand__c='a042400000QNjv9AAD',Item_Type__c=t.Id,Minimum_Level__c=5,supplier__c= s.Id);
    insert item;
             Item__c item2= new Item__c(AvailableQty__c=1 ,Name='test', quantity__c=1, Active__c=true, Model_number__c='qq2', price__c=5.50, brand__c='a042400000QNjv9AAD',Item_Type__c=t.Id,Minimum_Level__c=5,supplier__c= s.Id);
    insert item2;*/
            
            CartItem__c ci= createCartItem(item, 1, c);
            CartItem__c ci2= createCartItem(item2, 3, c);
            cartItems con= new cartItems(new ApexPages.StandardController(c));
            Budget__c b= con.getCurrentBudget(c.KAM__c);
            
            con.c=c;
            con.recordId=c.Id;
            con.citem=ci.id;
            con.cartItems=[SELECT id, item__c, cart__c, Item__r.AvailableQty__c, Item__r.quantity__c, Item__r.size__c, Item__r.colour__c, Item__r.item_type__c,  Item__r.image__c,Item__r.model_number__c,Item__r.name, Item__r.price__c, quantity__c FROM CartItem__c where cart__c =:c.Id];
    
            con.changeQty();
            con.totalPrice=5.50;
            con.budget=b;
            con.createOrder();
          
            
            cart__c c23=new cart__c(Customer__c=cont.ID,KAM__c=dylanUser.ID, shipping_address__c='qwer', status__c='Draft');
            insert c23;        
            CartItem__c ci23= new CartItem__c(item__c=item.Id, quantity__c=1, cart__c=c23.Id);
            insert ci23;
            cartItems con2= new cartItems(new ApexPages.StandardController(c23));
            con2.c=c23;
            con2.cartItems=[SELECT id, item__c, cart__c, Item__r.AvailableQty__c, Item__r.quantity__c, Item__r.size__c, Item__r.colour__c, Item__r.item_type__c,  Item__r.image__c,Item__r.model_number__c,Item__r.name, Item__r.price__c, quantity__c FROM CartItem__c where cart__c =:c23.Id];
    
            con2.totalPrice=5.5;
            con2.budget=b;
            con2.recordId=c23.Id;
            con2.citem=ci23.Id;
            
            con2.createApprovedOrder();
            
            con2.citem=ci23.id;
            con2.removeItem();
            
            cart__c c3=new cart__c(Customer__c=cont.ID,KAM__c=kellyUser.ID, shipping_address__c='qwer', status__c='Draft');
            insert c3;        
            CartItem__c ci3= new CartItem__c(item__c=item.Id, quantity__c=55, cart__c=c3.Id);
            insert ci3;
            cartItems con3= new cartItems(new ApexPages.StandardController(c3));
            con3.c=c3;
                    con3.cartItems=[SELECT id, item__c, cart__c, Item__r.AvailableQty__c, Item__r.quantity__c, Item__r.size__c, Item__r.colour__c, Item__r.item_type__c,  Item__r.image__c,Item__r.model_number__c,Item__r.name, Item__r.price__c, quantity__c FROM CartItem__c where cart__c =:c3.Id];
    
            con3.totalPrice=5.5;
            con3.budget=b;
            con3.recordId=c3.Id;
            con3.citem=ci3.Id;
            con3.createOrder();
            con3.createApprovedOrder();
        }

    }

}