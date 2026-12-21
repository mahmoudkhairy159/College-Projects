import java.util.*;
public class SSTF {

	public static int abs(int x,int y)
	{
		if(x>y)
			return x-y;
		if(y>x)
			return y-x;
		return  0;
	}
	static  int min(int x,int y)
	{
		if(x>=y)
			return y;
		if(y>x)
			return x;
		return 0;
	}
	public void sstf(Vector<Integer>p,int start)
	{
		long sum = 0;
		System.out.println("the SSTF sequence is: ");
		while (!p.isEmpty()) {
			int nearest = 0;
			long distance = Math.abs((long) p.get(0) - start);
			for (int i = 1; i < p.size(); i++) {
				long candidate = Math.abs((long) p.get(i) - start);
				// Break ties in favor of the lower cylinder.
				if (candidate < distance || (candidate == distance && p.get(i) < p.get(nearest))) {
					nearest = i;
					distance = candidate;
				}
			}
			start = p.remove(nearest);
			sum += distance;
			System.out.print(start + "    ");
		}
		System.out.println(" ");
		System.out.println("The total head movement of SSTF is:  "+sum);
		System.out.println("****************************************************** ");
	}
}
