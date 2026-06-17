@isTest
public class cartExtensionTest {
    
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
    
    public static Item__c createItem(Supplier__c s, Country__c c, String name, Integer quantity, Boolean active, String modelNumber, Decimal price, Brand__c b, Item_Type__c it,Integer minimumLevel ){
        
		Item__c item= new Item__c(Supplier__c=s.Id, country__c=c.id, Name=name, quantity__c=quantity, Active__c=true, Model_number__c=modelNumber, price__c=price, brand__c=b.ID,Item_Type__c=it.Id,Minimum_Level__c=minimumLevel);
		insert item;  
        
        return item;
    }
    
    @isTest
    public static void validateCartExtension(){
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        
        System.runAs(dylanUser){
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
        	Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
        	Contact cont = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP',a);
            
            cart__c c = createCart(cont,dylanUser, 'fsdfs','Draft');
            Supplier__c s = createSupplier('dylan.agius@betssongroup.com','Dylan');
            Item_Type__c it = createItemType('test');
            Item__c i = createItem(s, countryMalta, 'test', 50, true, 'qq', 5.5, brandRaceBets,it,5);
            
            cartExtension con= new cartExtension(new ApexPages.StandardController(c));
            con.brandValues=new List<String>();
            con.brandValues.add(brandRaceBets.id);
            con.countryValues=new List<String>();
            con.filter();
            con.countryValues=new List<String>();
            con.brandValues=new List<String>();
            con.filter();
            con.brandValues=new List<String>();
            con.brandValues.add(brandRaceBets.id);
            con.countryValues=new List<String>();
            con.countryValues.add(countryMalta.id);
            con.filter();
        }
 
        /*cart__c c=new cart__c(Customer__c='0031o00001Yzj42AAB',KAM__c='0051o00000AAB9FAAX', shipping_address__c='fsdfs', status__c='Draft');
  		Supplier__c s = new Supplier__c(Email__c='kelly.steer@imovo.com.mt', GDPR_Approved__c=true, Name='a');
insert s;   
        Item_Type__c t= new Item_Type__c(Name='test');
insert t;
        Item__c item= new Item__c(Supplier__c=s.Id, country__c='a092400001gTA8KAAW', Name='test', quantity__c=50, Active__c=true, Model_number__c='qq', price__c=5.50, brand__c='a042400000QNjv9AAD',Item_Type__c=t.Id,Minimum_Level__c=5);
insert item;
        insert c;
        cartExtension con= new cartExtension(new ApexPages.StandardController(c));
        con.brandValues=new List<String>();
        con.brandValues.add('a042400000QNjv9AAD');
        con.countryValues=new List<String>();
        con.filter();
        con.countryValues=new List<String>();
        con.brandValues=new List<String>();
        con.filter();
        con.brandValues=new List<String>();
        con.brandValues.add('a042400000QNjv9AAD');
        con.countryValues=new List<String>();
        con.countryValues.add('a092400001gTA8KAAW');
        con.filter();*/
    }

}