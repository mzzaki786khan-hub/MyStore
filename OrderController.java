package in.mystore.order;
import in.mystore.product.*;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;
import java.math.BigDecimal;
import java.util.*;
import java.util.concurrent.atomic.AtomicLong;
@RestController @RequestMapping("/api/orders") @CrossOrigin(origins="*")
public class OrderController {
 private final ProductRepository products;
 private final Map<Long,Map<String,Object>> orders=new java.util.concurrent.ConcurrentHashMap<>();
 private final AtomicLong ids=new AtomicLong(1000);
 public OrderController(ProductRepository products){this.products=products;}
 @PostMapping public Map<String,Object> create(@Valid @RequestBody OrderRequest req){
  BigDecimal subtotal=BigDecimal.ZERO; List<Map<String,Object>> lines=new ArrayList<>();
  for(var item:req.items()){
   Product p=products.findById(item.productId()).orElseThrow(()->new ResponseStatusException(HttpStatus.BAD_REQUEST,"Unknown product"));
   if(p.getStock()==null || p.getStock()<item.quantity()) throw new ResponseStatusException(HttpStatus.CONFLICT,"Insufficient stock");
   BigDecimal line=p.getSalePrice().multiply(BigDecimal.valueOf(item.quantity())); subtotal=subtotal.add(line);
   lines.add(Map.of("productId",p.getId(),"name",p.getName(),"quantity",item.quantity(),"unitPrice",p.getSalePrice()));
  }
  long id=ids.incrementAndGet(); BigDecimal delivery=subtotal.compareTo(new BigDecimal("499"))>=0?BigDecimal.ZERO:new BigDecimal("40");
  Map<String,Object> order=new LinkedHashMap<>(); order.put("id",id);order.put("customerName",req.customerName());
  order.put("phone",req.phone());order.put("address",req.address());order.put("items",lines);
  order.put("subtotal",subtotal);order.put("deliveryFee",delivery);order.put("total",subtotal.add(delivery));
  order.put("paymentMethod",req.paymentMethod());order.put("status","ORDER_PLACED"); orders.put(id,order); return order;
 }
 @GetMapping("/{id}") public Map<String,Object> get(@PathVariable Long id){
  var order=orders.get(id); if(order==null) throw new ResponseStatusException(HttpStatus.NOT_FOUND); return order;
 }
}
