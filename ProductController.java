package in.mystore.product;
import org.springframework.web.bind.annotation.*;
import java.util.List;
@RestController @RequestMapping("/api/products") @CrossOrigin(origins="*")
public class ProductController {
 private final ProductRepository repo;
 public ProductController(ProductRepository repo){this.repo=repo;}
 @GetMapping public List<Product> all(@RequestParam(required=false) String q){
  return (q==null || q.isBlank())?repo.findAll():repo.findByNameContainingIgnoreCase(q);
 }
 @GetMapping("/{id}") public Product one(@PathVariable Long id){
  return repo.findById(id).orElseThrow(()->new org.springframework.web.server.ResponseStatusException(org.springframework.http.HttpStatus.NOT_FOUND));
 }
}
